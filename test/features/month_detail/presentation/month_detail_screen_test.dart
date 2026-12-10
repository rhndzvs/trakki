import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// Sets up the defaults with a ₱500 daily rate and opens November 2026:
  /// the CLAUDE.md worked example (₱500 × 20 days).
  Future<void> openNovember(WidgetTester tester) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000)),
    );
    await pumpApp(tester, db);
    await goToTab(tester, 'Months');
    await tester.tap(find.text('November 2026'));
    await settle(tester);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await settle(tester);
  }

  testWidgets('shows the worked example figures', (tester) async {
    await openNovember(tester);
    expect(find.text('Nov 3, 2026 – Nov 30, 2026'), findsOneWidget);
    expect(find.text('₱10,000.00'), findsOneWidget); // allowance
    expect(find.text('₱500.00 × 20 days'), findsOneWidget);
    expect(find.text('₱1,760.00'), findsOneWidget); // commute budget
    expect(find.text('₱8,240.00'), findsOneWidget); // to split
    expect(
      find.text('The other 20% (₱1,648.00) goes to Savings.'),
      findsOneWidget,
    );
    // Savings goal, and left to spend (Wants ₱1,648 + Family ₱2,472): the
    // worked example happens to make them equal.
    expect(find.text('₱4,120.00'), findsNWidgets(2));
    expect(find.text('₱1,648.00'), findsOneWidget); // wants budget
    await unmount(tester);
  });

  testWidgets('9 onsite days shows the commute cost and warning', (
    tester,
  ) async {
    await openNovember(tester);
    await type(tester, 'Onsite days', '9');
    expect(find.text('₱1,980.00'), findsOneWidget);
    expect(find.text('9 × ₱220.00'), findsOneWidget);
    expect(find.text('₱220.00 over'), findsOneWidget);
    expect(
      find.textContaining('Commute is ₱220.00 over budget.'),
      findsOneWidget,
    );
    expect(find.text('Over budget'), findsOneWidget); // month badge
    await unmount(tester);
  });

  testWidgets('50/30/30 shows the over-allocation error', (tester) async {
    await openNovember(tester);
    await type(tester, 'Savings', '50');
    await type(tester, 'Wants', '30');
    expect(
      find.text(
        'Allocations total 110%. Reduce one category so the total is 100% '
        'or less.',
      ),
      findsOneWidget,
    );
    expect(find.text('Over 100%'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('changing the daily rate recalculates live', (tester) async {
    await openNovember(tester);
    await type(tester, 'Daily rate', '600');
    expect(find.text('₱12,000.00'), findsOneWidget);
    expect(find.text('₱600.00 × 20 days'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('invalid days show a message and are not saved', (tester) async {
    await openNovember(tester);
    await type(tester, 'Internship days', '40');
    expect(find.text('Use a number from 0 to 28.'), findsOneWidget);
    expect(find.text('₱10,000.00'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('add, delete and undo an entry', (tester) async {
    await openNovember(tester);
    await tester.ensureVisible(find.text('Add Wants'));
    await tester.tap(find.text('Add Wants'));
    await settle(tester);
    expect(find.text('Add Wants expense'), findsOneWidget);

    // Zero is rejected.
    await tester.enterText(field('Amount'), '0');
    await tester.tap(find.text('Add entry'));
    await settle(tester);
    expect(find.text('Enter an amount above ₱0.00.'), findsOneWidget);

    await tester.enterText(field('Amount'), '150');
    await tester.enterText(field('Note (optional)'), 'Snacks');
    await tester.tap(find.text('Add entry'));
    await settle(tester);

    expect(find.text('Snacks'), findsOneWidget);
    expect(find.text('₱1,498.00 left'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Delete Snacks'));
    await tester.tap(find.byTooltip('Delete Snacks'));
    await settle(tester);
    expect(find.text('Snacks'), findsNothing);
    expect(find.text('Entry deleted.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Snacks'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('an unknown month shows a friendly message', (tester) async {
    await openNovember(tester);
    GoRouter.of(tester.element(find.text("Nov 3, 2026 – Nov 30, 2026")))
        .go('/months/999');
    await settle(tester);
    expect(
      find.textContaining("This month couldn't be found."),
      findsOneWidget,
    );
    await unmount(tester);
  });
}
