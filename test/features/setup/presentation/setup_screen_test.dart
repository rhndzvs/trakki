import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/messages/validation_messages.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/plan_store.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// Opens the app on the first setup step, on Nov 3, 2026: the Intern
  /// preset starts today and ends 6 months later.
  Future<void> openSetup(WidgetTester tester) async {
    await tester.runAsync(() => AppStateRepository(db).setIntroSeen());
    await pumpApp(tester, db, today: DateTime(2026, 11, 3));
    expect(find.text('When is your internship?'), findsOneWidget);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('one question per step, with progress', (tester) async {
    await openSetup(tester);
    expect(find.text('Step 1 of 5'), findsOneWidget);
    expect(find.text('Start date'), findsOneWidget);
    expect(find.text('Nov 3, 2026'), findsOneWidget);
    // Months and weekdays are worked out live, as in Settings.
    expect(find.text('130'), findsOneWidget);
    // Back is an arrow beside the progress bar, not a button at the foot.
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Back'), findsNothing);

    await tapSetupNext(tester);
    expect(find.text('Step 2 of 5'), findsOneWidget);
    expect(find.text("What's your daily rate?"), findsOneWidget);
    expect(field('Daily rate (optional)'), findsOneWidget);
    expect(find.text('Start date'), findsNothing);

    await tapSetupNext(tester);
    expect(find.text('Step 3 of 5'), findsOneWidget);
    expect(field('Cost per onsite day'), findsOneWidget);
    expect(field('Monthly commute limit'), findsOneWidget);

    await tapSetupNext(tester);
    expect(find.text('Step 4 of 5'), findsOneWidget);
    expect(field('Savings'), findsOneWidget);
    expect(find.text('The other 20% goes to Savings.'), findsOneWidget);

    await tapSetupNext(tester);
    expect(find.text('Step 5 of 5'), findsOneWidget);
    expect(find.text('Check your plan'), findsOneWidget);
    expect(find.text('Start planning'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a bad daily rate keeps you on its step', (tester) async {
    await openSetup(tester);
    await tapSetupNext(tester);
    await tester.enterText(field('Daily rate (optional)'), '500.123');
    await tapSetupNext(tester);

    expect(find.text('Use at most 2 decimal places.'), findsOneWidget);
    expect(find.text(ValidationMessages.fixFields), findsOneWidget);
    expect(find.text('Step 2 of 5'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a missing commute cost keeps you on its step', (tester) async {
    await openSetup(tester);
    await tapSetupNext(tester);
    await tapSetupNext(tester);
    await tester.enterText(field('Cost per onsite day'), '');
    await tapSetupNext(tester);

    expect(find.text('Enter an amount.'), findsOneWidget);
    expect(find.text('Step 3 of 5'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a split over 100% shows the error and blocks Next', (
    tester,
  ) async {
    await openSetup(tester);
    for (var i = 0; i < 3; i++) {
      await tapSetupNext(tester);
    }
    await tester.enterText(field('Savings'), '50');
    await tester.enterText(field('Wants'), '30');
    await tester.pump();
    expect(find.text(ValidationMessages.overAllocated(11000)), findsOneWidget);

    await tapSetupNext(tester);
    expect(find.text('Step 4 of 5'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Back keeps what was typed', (tester) async {
    await openSetup(tester);
    await tapSetupNext(tester);
    await tester.enterText(field('Daily rate (optional)'), '650');
    await tapSetupNext(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('Step 2 of 5'), findsOneWidget);
    expect(find.text('650'), findsOneWidget);

    // System back does the same.
    await tapSetupNext(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Step 2 of 5'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('review sums up every answer and Edit jumps to that step', (
    tester,
  ) async {
    await openSetup(tester);
    await tapSetupNext(tester);
    await tester.enterText(field('Daily rate (optional)'), '500');
    for (var i = 0; i < 3; i++) {
      await tapSetupNext(tester);
    }

    expect(find.text('Nov 3, 2026 – May 3, 2027'), findsOneWidget);
    expect(find.text('7 months · 130 weekdays'), findsOneWidget);
    expect(find.text('₱500.00'), findsOneWidget);
    expect(find.text('₱220.00 per onsite day'), findsOneWidget);
    expect(find.text('Up to ₱1,760.00 a month'), findsOneWidget);
    expect(
      find.text('Savings 30% · Wants 20% · Family Support 30%'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Edit commute'));
    await settle(tester);
    expect(find.text('Step 3 of 5'), findsOneWidget);
    await tester.enterText(field('Cost per onsite day'), '250');
    await tapSetupNext(tester);
    await tapSetupNext(tester);
    expect(find.text('₱250.00 per onsite day'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('an empty daily rate offers Skip for now, which goes on', (
    tester,
  ) async {
    await openSetup(tester);
    await tapText(tester, 'Next');
    expect(find.text('Skip for now'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tapText(tester, 'Skip for now');
    expect(find.text('Step 3 of 5'), findsOneWidget);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    // Skipped, so the review says so.
    expect(find.text('Not set yet'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('typing a rate turns Skip for now into Next, and back', (
    tester,
  ) async {
    await openSetup(tester);
    await tapText(tester, 'Next');

    await tester.enterText(field('Daily rate (optional)'), '5');
    await tester.pump();
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip for now'), findsNothing);

    await tester.enterText(field('Daily rate (optional)'), '');
    await tester.pump();
    expect(find.text('Skip for now'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    // Only spaces counts as empty, as it does when saved.
    await tester.enterText(field('Daily rate (optional)'), '  ');
    await tester.pump();
    expect(find.text('Skip for now'), findsOneWidget);

    // Other steps always say Next, and a typed rate stays Next on return.
    await tester.enterText(field('Daily rate (optional)'), '500');
    await tester.pump();
    await tapText(tester, 'Next');
    expect(find.text('Next'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('Next'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Start planning saves, welcomes, then opens the Dashboard', (
    tester,
  ) async {
    await openSetup(tester);
    await tapSetupNext(tester);
    await tester.enterText(field('Daily rate (optional)'), '500');
    for (var i = 0; i < 3; i++) {
      await tapSetupNext(tester);
    }
    await tapText(tester, 'Start planning');

    expect(find.text("You're all set!"), findsOneWidget);
    expect(
      find.text('Trakki made 7 monthly budgets for Nov 3, 2026 – May 3, 2027.'),
      findsOneWidget,
    );
    final saved = await tester.runAsync(() => PlanStore(db: db).activePlan);
    expect(saved!.defaultDailyRate, 50000);
    expect(saved.name, 'Internship');

    await tapText(tester, 'Go to Dashboard');
    expect(find.text('Total Internship Allowance'), findsOneWidget);
    // 130 weekdays × ₱500.
    expect(find.text('₱65,000.00'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a start date in the past makes every month up to today', (
    tester,
  ) async {
    await tester.runAsync(() => AppStateRepository(db).setIntroSeen());
    await pumpApp(tester, db, today: DateTime(2026, 12, 11));
    expect(find.text('Dec 11, 2026'), findsOneWidget);

    // Type Nov 3, 2026 into the picker's text mode.
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Start date, ')));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      ),
      '11/03/2026',
    );
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.text('Nov 3, 2026'), findsOneWidget);

    await completeSetup(tester, dailyRate: '500');
    await goToTab(tester, 'Months');
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    // ₱500 × 20 weekdays from Nov 3.
    expect(find.text('₱10,000.00'), findsOneWidget);

    // An entry can be logged in the past month.
    await tester.tap(find.text('November 2026'));
    await settle(tester);
    await tester.ensureVisible(find.text('Add Wants'));
    await tester.tap(find.text('Add Wants'));
    await settle(tester);
    await tester.enterText(field('Amount'), '450');
    await tester.tap(find.widgetWithText(FilledButton, 'Add entry'));
    await settle(tester);
    expect(
      find.text('Added ₱450.00 to Wants in November 2026.'),
      findsOneWidget,
    );
    final stored = await tester.runAsync(() => PlanStore(db: db).backup.read());
    // A past month starts on its first day, as before.
    expect(stored!.entries.single.date, DateTime.utc(2026, 11, 1));
    await unmount(tester);
  });
}
