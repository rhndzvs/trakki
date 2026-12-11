import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/data/app_database.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/plan_store.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// The app with a ₱500 rate, on Nov 15, 2026 unless [today] is given.
  Future<void> start(WidgetTester tester, {DateTime? today}) async {
    await tester.runAsync(() => PlanStore(db: db).seedIntern());
    await pumpApp(tester, db, today: today);
  }

  // The dashboard has its own month arrows, so look inside the sheet only.
  Finder inSheet(Finder f) =>
      find.descendant(of: find.byType(BottomSheet), matching: f);
  Finder field(String label) =>
      inSheet(find.widgetWithText(TextFormField, label));

  Future<void> openQuickAdd(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Add entry'));
    await settle(tester);
  }

  Future<void> tapInSheet(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(inSheet(f));
    await tester.tap(inSheet(f));
    await settle(tester);
  }

  testWidgets('the center button sits between the two tabs', (tester) async {
    await start(tester);

    final dashboard = tester.getCenter(find.text('Dashboard').last);
    final add = tester.getCenter(find.byTooltip('Add entry'));
    final months = tester.getCenter(find.text('Months').last);
    expect(
      add.dx,
      moreOrLessEquals(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      ),
    );
    expect(dashboard.dx, lessThan(add.dx));
    expect(months.dx, greaterThan(add.dx));
    expect(find.byType(NavigationDestination), findsNWidgets(2));
    final fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    expect(fab.backgroundColor, AppColors.primary);
  });

  testWidgets('adds an entry from the Dashboard; every screen updates', (
    tester,
  ) async {
    await start(tester);
    await openQuickAdd(tester);

    // Starts on the current month, with today's date.
    expect(inSheet(find.text('November 2026')), findsOneWidget);
    expect(inSheet(find.text('Nov 15, 2026')), findsOneWidget);

    // A category is required.
    await tester.enterText(field('Amount'), '1800');
    await tapInSheet(tester, find.widgetWithText(FilledButton, 'Add entry'));
    expect(
      inSheet(find.text('Choose Savings, Wants or Family Support.')),
      findsOneWidget,
    );

    // Pick Wants and move to December; the date moves into December too.
    await tapInSheet(tester, find.widgetWithText(ChoiceChip, 'Wants'));
    // The message clears, and the check mark replaces the Wants icon.
    expect(
      inSheet(find.text('Choose Savings, Wants or Family Support.')),
      findsNothing,
    );
    final wants = tester.widget<ChoiceChip>(
      inSheet(find.widgetWithText(ChoiceChip, 'Wants')),
    );
    expect(wants.selected, isTrue);
    expect(wants.avatar, isNull);
    await tapInSheet(tester, find.byTooltip('Next month'));
    expect(inSheet(find.text('December 2026')), findsOneWidget);
    expect(inSheet(find.text('Dec 1, 2026')), findsOneWidget);

    await tester.enterText(field('Note (optional)'), 'Concert ticket');
    await tapInSheet(tester, find.widgetWithText(FilledButton, 'Add entry'));

    expect(find.byType(BottomSheet), findsNothing);
    expect(
      find.text('Added ₱1,800.00 to Wants in December 2026.'),
      findsOneWidget,
    );
    // Dashboard: the Wants total and the alert banner.
    expect(find.text('₱1,800.00'), findsWidgets);
    expect(
      find.textContaining('Wants spending is 92% of budget in December'),
      findsOneWidget,
    );

    // Months list: December is near its Wants limit.
    await goToTab(tester, 'Months');
    await tester.scrollUntilVisible(find.text('Near limit'), 200);
    expect(find.text('Near limit'), findsOneWidget);

    // Month detail lists the entry.
    await tester.tap(find.text('December 2026'));
    await settle(tester);
    await tester.ensureVisible(find.text('Concert ticket'));
    expect(find.text('Concert ticket'), findsOneWidget);
  });

  testWidgets('on a month detail screen it starts on that month', (
    tester,
  ) async {
    await start(tester);
    await goToTab(tester, 'Months');
    await tester.scrollUntilVisible(find.text('February 2027'), 300);
    // Centered, so the bottom bar never covers it.
    await Scrollable.ensureVisible(
      tester.element(find.text('February 2027')),
      alignment: 0.5,
    );
    await settle(tester);
    await tester.tap(find.text('February 2027'));
    await settle(tester);

    await openQuickAdd(tester);
    expect(inSheet(find.text('February 2027')), findsOneWidget);
    expect(inSheet(find.text('Feb 1, 2027')), findsOneWidget);

    await tapInSheet(tester, find.widgetWithText(ChoiceChip, 'Family Support'));
    await tester.enterText(field('Amount'), '3000');
    await tapInSheet(tester, find.widgetWithText(FilledButton, 'Add entry'));
    expect(
      find.text('Added ₱3,000.00 to Family Support in February 2027.'),
      findsOneWidget,
    );

    // The open month updates live.
    await tester.ensureVisible(find.text('₱3,000.00').first);
    expect(find.text('₱3,000.00'), findsWidgets);
  });

  testWidgets('outside the internship it starts on the nearest month', (
    tester,
  ) async {
    await start(tester, today: DateTime(2027, 8, 1));
    await openQuickAdd(tester);
    expect(inSheet(find.text('May 2027')), findsOneWidget);
    // The last month: no later month to move to.
    final next = tester.widget<IconButton>(
      inSheet(find.widgetWithIcon(IconButton, Icons.chevron_right_rounded)),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('closing the sheet adds nothing', (tester) async {
    await start(tester);
    await openQuickAdd(tester);
    await tapInSheet(tester, find.widgetWithText(ChoiceChip, 'Savings'));
    await tester.enterText(field('Amount'), '500');

    await tester.tapAt(const Offset(20, 20)); // outside the sheet
    await settle(tester);

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.textContaining('Added'), findsNothing);
    expect(find.text('₱500.00'), findsNothing);
  });

  testWidgets("a month's own Add button keeps its category and month", (
    tester,
  ) async {
    await start(tester);
    await goToTab(tester, 'Months');
    await tester.tap(find.text('November 2026'));
    await settle(tester);
    await tester.ensureVisible(find.text('Add Wants'));
    await tester.tap(find.text('Add Wants'));
    await settle(tester);

    expect(inSheet(find.text('Add Wants expense')), findsOneWidget);
    expect(inSheet(find.byType(ChoiceChip)), findsNothing);
    expect(inSheet(find.byTooltip('Next month')), findsNothing);

    await tester.enterText(field('Amount'), '150');
    await tapInSheet(tester, find.widgetWithText(FilledButton, 'Add entry'));
    expect(
      find.text('Added ₱150.00 to Wants in November 2026.'),
      findsOneWidget,
    );
  });

  testWidgets('the sheet passes the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await start(tester);
    await openQuickAdd(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
