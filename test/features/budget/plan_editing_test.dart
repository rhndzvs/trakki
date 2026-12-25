import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/inputs/app_switch_tile.dart';

import 'budget_test_harness.dart';

void main() {
  late BudgetHarness h;

  setUp(() => h = BudgetHarness());

  Finder tileText(String category, String text) =>
      BudgetHarness.tileText(category, text);

  bool saveEnabled(WidgetTester tester) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed !=
      null;

  /// Intern plan, ₱700 × 20 workdays = ₱14,000.00 in 2026-11.
  Future<void> openInternWith20Days(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await h.open(tester);
    await h.type(tester, 'Workdays', '20');
  }

  testWidgets('Intern reference case with 8 onsite days entered in the sheet', (
    tester,
  ) async {
    await openInternWith20Days(tester);

    await h.tapText(tester, 'Commute');
    // Saved as fixed, so the sheet opens on Fixed amount with ₱1,760.00.
    expect(BudgetHarness.fieldText(tester, 'Amount'), '1,760.00');
    await h.type(tester, 'Onsite days', '8');
    expect(find.text('Actual cost'), findsOneWidget);
    expect(find.text('₱1,760.00'), findsWidgets);
    await h.tapText(tester, 'Save');

    expect(find.text('Save'), findsNothing); // sheet closed
    expect(find.text('₱14,000.00'), findsNWidgets(2));
    expect(tileText('Commute', 'Used all of it'), findsOneWidget);
    expect(tileText('Savings', '₱5,240.00 to go'), findsOneWidget);
    expect(find.text('₱1,040.00'), findsOneWidget);
    expect((await h.allocation(tester, '2026-11', 'Commute')).units, 8);
    await h.close(tester);
  });

  testWidgets('an invalid quantity disables Save and writes nothing', (
    tester,
  ) async {
    await openInternWith20Days(tester);
    final before = await h.allocation(tester, '2026-11', 'Commute');

    await h.tapText(tester, 'Commute');
    await h.type(tester, 'Onsite days', '8');
    expect(saveEnabled(tester), isTrue);

    await h.type(tester, 'Onsite days', '40');
    expect(find.text('Enter a number from 0 to 31.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);
    // The cost no longer uses the old 8 days (8 × ₱220 = ₱1,760.00).
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('₱0.00'),
      ),
      findsOneWidget,
    );

    await h.type(tester, 'Onsite days', '');
    expect(find.text('Enter a number.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);

    await h.type(tester, 'Onsite days', '9');
    expect(saveEnabled(tester), isTrue);
    await h.type(tester, 'Onsite days', '32');
    expect(saveEnabled(tester), isFalse);

    // Close the sheet without saving: nothing was written.
    await tester.tapAt(const Offset(20, 20));
    await h.settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    final after = await h.allocation(tester, '2026-11', 'Commute');
    expect(after.units, before.units);
    expect(after.updatedAt, before.updatedAt);
    await h.close(tester);
  });

  testWidgets('0 onsite days: Commute is on track with ₱1,760.00 left', (
    tester,
  ) async {
    await openInternWith20Days(tester);

    await h.tapText(tester, 'Commute');
    await h.type(tester, 'Onsite days', '0');
    await h.tapText(tester, 'Save');

    expect(tileText('Commute', 'On track'), findsOneWidget);
    // Allocated and Left.
    expect(tileText('Commute', '₱1,760.00'), findsNWidgets(2));
    expect((await h.allocation(tester, '2026-11', 'Commute')).units, 0);
    await h.close(tester);
  });

  testWidgets('editing a percent updates the summary; fixed starts empty', (
    tester,
  ) async {
    await openInternWith20Days(tester);

    await h.tapText(tester, 'Wants');
    expect(BudgetHarness.fieldText(tester, 'Percent of income'), '20');
    await h.type(tester, 'Percent of income', '25');
    expect(find.text('₱3,500.00'), findsWidgets); // this comes to
    expect(find.text('₱340.00'), findsOneWidget); // unallocated preview
    await h.tapText(tester, 'Save');

    expect(find.text('₱340.00'), findsOneWidget); // summary
    expect(find.text('₱13,660.00'), findsOneWidget); // total allocated
    expect((await h.allocation(tester, '2026-11', 'Wants')).value, 2500);

    // Switching to Fixed converts nothing: the field starts empty.
    await h.tapText(tester, 'Wants');
    await h.tapText(tester, 'Fixed amount');
    expect(BudgetHarness.fieldText(tester, 'Amount'), '');
    expect(saveEnabled(tester), isFalse);
    await h.type(tester, 'Amount', '3000');
    await h.tapText(tester, 'Save');

    final wants = await h.allocation(tester, '2026-11', 'Wants');
    expect(wants.mode, 'fixed');
    expect(wants.value, 300000);
    expect(tileText('Wants', '₱3,000.00'), findsWidgets);
    await h.close(tester);
  });

  testWidgets('a change that puts the plan over is blocked with the excess', (
    tester,
  ) async {
    await openInternWith20Days(tester);

    await h.tapText(tester, 'Wants');
    await h.type(tester, 'Percent of income', '30');
    expect(
      find.text('This puts your budget ₱360.00 over your income.'),
      findsOneWidget,
    );
    expect(saveEnabled(tester), isFalse);

    await h.type(tester, 'Percent of income', '27');
    expect(find.textContaining('over your income.'), findsNothing);
    expect(saveEnabled(tester), isTrue);
    await h.close(tester);
  });

  testWidgets('already over: improving is allowed, worsening is blocked', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    await h.open(tester);
    // ₱7,000 income against ₱1,760 + 80%: ₱360.00 over.
    await h.type(tester, 'Workdays', '10');
    expect(
      find.text(
        'Your budget is ₱360.00 over your income. Lower an allocation to '
        'fix it.',
      ),
      findsOneWidget,
    );

    await h.tapText(tester, 'Wants');
    await h.type(tester, 'Percent of income', '15');
    expect(
      find.text('Your budget is still ₱10.00 over your income.'),
      findsOneWidget,
    );
    expect(saveEnabled(tester), isTrue);

    await h.type(tester, 'Percent of income', '21');
    expect(
      find.text('This puts your budget ₱430.00 over your income.'),
      findsOneWidget,
    );
    expect(saveEnabled(tester), isFalse);

    await h.type(tester, 'Percent of income', '15');
    await h.tapText(tester, 'Save');
    expect((await h.allocation(tester, '2026-11', 'Wants')).value, 1500);
    expect(
      find.text(
        'Your budget is ₱10.00 over your income. Lower an allocation to '
        'fix it.',
      ),
      findsOneWidget,
    );
    await h.close(tester);
  });

  testWidgets('the leftover switch changes the savings target per period', (
    tester,
  ) async {
    await openInternWith20Days(tester);
    expect(tileText('Savings', '₱5,240.00 to go'), findsOneWidget);

    await h.tapText(tester, 'Add leftover to savings');
    expect(tileText('Savings', '₱4,200.00 to go'), findsOneWidget);

    // October has its own switch, still on.
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(
      tester.widget<AppSwitchTile>(find.byType(AppSwitchTile)).value,
      isTrue,
    );

    // November kept its setting.
    await tester.tap(find.byTooltip('Next period'));
    await h.settle(tester);
    expect(
      tester.widget<AppSwitchTile>(find.byType(AppSwitchTile)).value,
      isFalse,
    );
    expect(tileText('Savings', '₱4,200.00 to go'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('only the savings sheet has a note, naming the leftover switch', (
    tester,
  ) async {
    const note =
        'Any leftover money is added on top of this when '
        '"Add leftover to savings" is on.';
    await openInternWith20Days(tester);
    // The quoted name is the switch's real label.
    expect(
      find.widgetWithText(AppSwitchTile, 'Add leftover to savings'),
      findsOneWidget,
    );

    await h.tapText(tester, 'Savings');
    expect(find.text(note), findsOneWidget);
    await h.tapText(tester, 'Save');

    await h.tapText(tester, 'Wants');
    expect(find.text('This comes to'), findsOneWidget);
    expect(find.text(note), findsNothing);
    await h.close(tester);
  });

  testWidgets('no savings category: the switch is disabled and says why', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final savings = await h.categoryId(tester, 'Savings');
    await h.run(
      tester,
      () => h.data.read(categoryRepositoryProvider).archive(savings),
    );
    // An archived category with a plan in the period still belongs to it
    // (PeriodCategories), so remove the plan too.
    await h.run(
      tester,
      () =>
          h.data.read(allocationRepositoryProvider).remove('2026-11', savings),
    );
    await h.open(tester);

    expect(find.text('Add a savings category to use this.'), findsOneWidget);
    final tile = tester.widget<AppSwitchTile>(find.byType(AppSwitchTile));
    expect(tile.onChanged, isNull);
    expect(tile.value, isFalse);
    await h.close(tester);
  });

  testWidgets('an earlier period copies the nearest plan, once', (
    tester,
  ) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final commute = await h.categoryId(tester, 'Commute');
    await h.run(
      tester,
      () => h.data
          .read(allocationRepositoryProvider)
          .setUnits('2026-11', commute, 8),
    );
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data.read(categoryRepositoryProvider).archive(wants),
    );
    await h.open(tester);
    expect(find.textContaining('Plan copied'), findsNothing);

    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(
      find.text(
        'Plan copied from Nov 3 - Dec 2, 2026. Edit anything you like.',
      ),
      findsOneWidget,
    );
    final october = await h.allocations(tester, '2026-10');
    expect(october, hasLength(3)); // Wants is archived, so not copied
    expect(october.every((r) => r.units == null), isTrue);
    expect(tileText('Commute', '₱1,760.00'), findsWidgets);

    // Let the snackbar time out, then come back: no second copy or message.
    await tester.pump(const Duration(seconds: 5));
    await h.settle(tester);
    await tester.tap(find.byTooltip('Next period'));
    await h.settle(tester);
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.textContaining('Plan copied'), findsNothing);
    expect(await h.allocations(tester, '2026-10'), hasLength(3));
    await h.close(tester);
  });

  testWidgets('editing one period leaves the other unchanged', (tester) async {
    h.useTallPhone(tester);
    // The income source started in October, so October has income too.
    await h.onboard(tester, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10');
    await h.open(tester);
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    // October needs income first, or its copied ₱1,760.00 Commute is
    // already over and a percent change cannot lower that.
    await h.type(tester, 'Workdays', '20');

    await h.tapText(tester, 'Wants');
    await h.type(tester, 'Percent of income', '25');
    await h.tapText(tester, 'Save');

    expect((await h.allocation(tester, '2026-10', 'Wants')).value, 2500);
    expect((await h.allocation(tester, '2026-11', 'Wants')).value, 2000);
    await h.close(tester);
  });

  testWidgets('typing in the sheet is never overwritten', (tester) async {
    await openInternWith20Days(tester);
    final wants = await h.categoryId(tester, 'Wants');

    await h.tapText(tester, 'Wants');
    await h.type(tester, 'Percent of income', '2');

    // Saved elsewhere while the field still has focus.
    await h.run(
      tester,
      () => h.data
          .read(allocationRepositoryProvider)
          .set(
            periodKey: '2026-11',
            categoryId: wants,
            mode: AllocationMode.percent,
            value: 4500,
          ),
    );
    await h.settle(tester);

    expect(BudgetHarness.fieldText(tester, 'Percent of income'), '2');
    await h.close(tester);
  });
}
