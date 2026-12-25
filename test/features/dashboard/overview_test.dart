import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/usecases/category_actions.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/dashboard/presentation/screens/overview_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/custom_range_sheet.dart';
import 'package:trakki/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/overview_charts.dart';
import 'package:trakki/features/dashboard/presentation/widgets/range_chips.dart';
import 'package:trakki/features/dashboard/presentation/widgets/where_it_went_card.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

const IncomeDraft allowance = IncomeDraft(
  name: 'Allowance',
  payModel: PayModel.fixed,
  amount: Money(1000000),
);

void main() {
  late BudgetHarness h;

  // Today is Nov 20, 2026; with start day 3 today's period is 2026-11
  // (Nov 3 - Dec 2).
  setUp(() => h = BudgetHarness());

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  /// The Intern template with ₱700 × 20 workdays and 8 onsite days in
  /// 2026-11: the PRD 6.5 reference case. One write per run.
  Future<void> internReference(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final source = await h.run(
      tester,
      () async => (await h.db.select(h.db.incomeSourcesTable).get()).single,
    );
    await h.run(
      tester,
      () => h.data
          .read(periodIncomeRepositoryProvider)
          .setUnits('2026-11', source.id, 20),
    );
    final commute = await h.categoryId(tester, 'Commute');
    await h.run(
      tester,
      () => h.data
          .read(allocationRepositoryProvider)
          .setUnits('2026-11', commute, 8),
    );
  }

  Future<void> addExpense(
    WidgetTester tester,
    String categoryName,
    int minor,
    DateTime on,
  ) async {
    final id = await h.categoryId(tester, categoryName);
    await h.run(
      tester,
      () => h.data
          .read(transactionRepositoryProvider)
          .add(
            type: TransactionType.expense,
            amount: Money(minor),
            occurredOn: on,
            categoryId: id,
          ),
    );
    await h.settle(tester);
  }

  /// The amount on the KPI card labelled [label].
  String kpi(WidgetTester tester, String label) {
    final card = find.ancestor(
      of: find.text(label),
      matching: find.byType(KpiCard),
    );
    final text = tester.widget<MoneyText>(
      find.descendant(of: card, matching: find.byType(MoneyText)),
    );
    return text.formatter.format(text.money);
  }

  /// The amount on [category]'s row in "Where it went".
  String went(WidgetTester tester, String category) {
    final text = tester.widget<MoneyText>(
      find.descendant(
        of: find.widgetWithText(WhereItWentRow, category),
        matching: find.byType(MoneyText),
      ),
    );
    return text.formatter.format(text.money);
  }

  /// The Balance card's income and expenses.
  ({String income, String expenses}) balance(WidgetTester tester) {
    final card = tester.widget<BalanceCard>(find.byType(BalanceCard));
    return (
      income: card.formatter.format(card.balance.income),
      expenses: card.formatter.format(card.balance.expenses),
    );
  }

  Finder caption(String text) => find.text(text);

  /// The chips scroll sideways, so later ones start off screen.
  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    await h.settle(tester);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  testWidgets('the Intern reference case matches the Budget tab', (
    tester,
  ) async {
    await internReference(tester);
    await launch(tester);

    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(caption('Nov 3, 2026 - Dec 2, 2026 · 1 period'), findsOneWidget);
    expect(balance(tester), (income: '₱14,000.00', expenses: '₱1,760.00'));
    expect(went(tester, 'Commute'), '₱1,760.00'); // 8 × ₱220
    expect(went(tester, 'Savings'), '₱0.00');
    expect(went(tester, 'Wants'), '₱0.00');
    expect(went(tester, 'Family Support'), '₱0.00');
    expect(kpi(tester, 'Spent'), '₱1,760.00');
    expect(kpi(tester, 'Saved'), '₱0.00');

    // Side by side, the same height.
    final spent = tester.getRect(find.widgetWithText(KpiCard, 'Spent'));
    final saved = tester.getRect(find.widgetWithText(KpiCard, 'Saved'));
    expect(spent.right, lessThan(saved.left));
    expect(spent.top, saved.top);
    expect(spent.size, saved.size);

    // Another range has its own totals, equal here: one month of data.
    await tapChip(tester, 'All time');
    expect(kpi(tester, 'Income'), '₱14,000.00');
    expect(kpi(tester, 'Spent'), '₱1,760.00');

    // The Budget tab shows the same income and commute cost.
    await goTo(tester, 'Budget');
    expect(find.text('₱14,000.00'), findsWidgets);
    expect(find.text('₱1,760.00'), findsWidgets);
    await h.close(tester);
  });

  testWidgets('a new transaction updates the cards in place', (tester) async {
    await internReference(tester);
    await launch(tester);
    await tapChip(tester, 'All time');
    expect(went(tester, 'Wants'), '₱0.00');

    await addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    expect(went(tester, 'Wants'), '₱500.00');
    expect(kpi(tester, 'Spent'), '₱2,260.00');

    // A deposit is saved, never spent.
    await addExpense(tester, 'Savings', 100000, DateTime.utc(2026, 11, 11));
    expect(kpi(tester, 'Saved'), '₱1,000.00');
    expect(kpi(tester, 'Spent'), '₱2,260.00');
    await h.close(tester);
  });

  testWidgets('presets change the figures and the caption', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    // ₱10,000 a month from October: data in two periods only.
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await launch(tester);

    expect(balance(tester).income, '₱10,000.00');
    expect(caption('Nov 3, 2026 - Dec 2, 2026 · 1 period'), findsOneWidget);

    await tapChip(tester, 'Last 6');
    expect(kpi(tester, 'Income'), '₱20,000.00');
    expect(caption('Oct 3, 2026 - Dec 2, 2026 · 2 periods'), findsOneWidget);

    await tapChip(tester, 'All time');
    expect(caption('Oct 3, 2026 - Dec 2, 2026 · 2 periods'), findsOneWidget);

    // The choice survives a tab switch.
    await goTo(tester, 'Budget');
    await goTo(tester, 'Home');
    expect(caption('Oct 3, 2026 - Dec 2, 2026 · 2 periods'), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('the custom range sheet validates and applies', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await launch(tester);

    await tapChip(tester, 'Custom');
    final save = find.widgetWithText(AppButton, 'Save');
    bool saveEnabled() => tester.widget<AppButton>(save).onPressed != null;
    expect(saveEnabled(), isTrue); // Nov to Nov

    // To one back (October), From still November: From is after To.
    await tester.tap(find.byTooltip('Previous period').last);
    await h.settle(tester);
    expect(find.text(CustomRangeSheet.fromAfterToMessage), findsOneWidget);
    expect(saveEnabled(), isFalse);

    // From two back (September): valid again.
    await tester.tap(find.byTooltip('Previous period').first);
    await h.settle(tester);
    await tester.tap(find.byTooltip('Previous period').first);
    await h.settle(tester);
    expect(find.text(CustomRangeSheet.fromAfterToMessage), findsNothing);
    expect(saveEnabled(), isTrue);
    await tester.tap(save);
    await h.settle(tester);

    // September had no data, so the range starts at October.
    expect(caption('Oct 3, 2026 - Nov 2, 2026 · 1 period'), findsOneWidget);
    expect(kpi(tester, 'Income'), '₱10,000.00');
    await h.close(tester);
  });

  testWidgets('an archived category shows only with data in range', (
    tester,
  ) async {
    await internReference(tester);
    final gifts = await h.run(
      tester,
      () => h.data
          .read(categoryActionsProvider)
          .add(
            const CategoryDraft(
              name: 'Gifts',
              kind: CategoryKind.spending,
              iconKey: 'gift',
              colorKey: 'gold',
            ),
          ),
    );
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(gifts.id),
    );
    await addExpense(tester, 'Wants', 30000, DateTime.utc(2026, 11, 9));
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(wants),
    );
    await launch(tester);

    expect(went(tester, 'Wants'), '₱300.00');
    expect(
      find.descendant(
        of: find.widgetWithText(WhereItWentRow, 'Wants'),
        matching: find.text('Archived'),
      ),
      findsOneWidget,
    );
    expect(find.text('Gifts'), findsNothing);
    await h.close(tester);
  });

  testWidgets('an empty database shows only the getting-started card', (
    tester,
  ) async {
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await launch(tester);
    expect(find.byType(GettingStartedCard), findsOneWidget);
    expect(find.byType(RangeChips), findsNothing);
    expect(find.byType(KpiCard), findsNothing);
    await h.close(tester);
  });

  testWidgets('no categories: no "Where it went", and the charts show their '
      'empty states', (tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester, template: StarterTemplates.blank, income: null);
    await h.addIncome(tester, startsInPeriod: '2026-10', income: allowance);
    await launch(tester);

    expect(balance(tester).income, '₱10,000.00');
    expect(find.byType(WhereItWentCard), findsNothing);
    expect(find.text(OverviewCharts.noSavings), findsOneWidget);
    expect(find.text(OverviewCharts.noCategories), findsOneWidget);
    expect(
      find.bySemanticsLabel('Income per period: Nov ₱10,000.00'),
      findsOneWidget,
    );
    await tapChip(tester, 'All time'); // two periods
    expect(find.text(OverviewCharts.noSpending), findsOneWidget);
    await h.close(tester);
  });

  testWidgets('every chart has a screen reader summary', (tester) async {
    await internReference(tester);
    await addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    await launch(tester);

    expect(
      find.bySemanticsLabel('Income per period: Nov ₱14,000.00'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Savings progress: Nov saved ₱0.00 of ₱5,240.00 target',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Budget versus actual: Commute budget ')),
      findsOneWidget,
    );
    await h.close(tester);
  });

  testWidgets('"Spending by category" shows only for more than one period', (
    tester,
  ) async {
    await internReference(tester);
    await addExpense(tester, 'Wants', 50000, DateTime.utc(2026, 11, 10));
    await addExpense(tester, 'Wants', 20000, DateTime.utc(2026, 10, 10));
    await launch(tester);

    // "Where it went" already shows one period's amounts.
    expect(find.byType(WhereItWentCard), findsOneWidget);
    expect(find.text('Spending by category'), findsNothing);

    await tapChip(tester, 'All time');
    expect(went(tester, 'Wants'), '₱700.00');
    expect(
      find.bySemanticsLabel(
        'Spending by category: Oct: Wants ₱200.00; '
        'Nov: Commute ₱1,760.00, Wants ₱500.00',
      ),
      findsOneWidget,
    );
    await h.close(tester);
  });

  testWidgets('figures do not overflow at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await internReference(tester);
    await launch(tester);
    expect(find.byType(KpiCard), findsWidgets);
    expect(tester.takeException(), isNull);
    await tapChip(tester, 'All time'); // with Income
    expect(tester.takeException(), isNull);
    await h.close(tester);
  });
}
