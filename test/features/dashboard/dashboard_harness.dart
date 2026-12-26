import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/where_it_went_card.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

const IncomeDraft allowance = IncomeDraft(
  name: 'Allowance',
  payModel: PayModel.fixed,
  amount: Money(1000000),
);

/// The whole app for the Home and Insights tests. Today is Nov 20, 2026;
/// with start day 3 today's period is 2026-11 (Nov 3 - Dec 2).
class DashboardHarness extends BudgetHarness {
  Future<void> launch(
    WidgetTester tester, {
    DateTime Function() clock = budgetClock,
    AsyncValue<DashboardView>? view,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          if (view != null) dashboardSummaryProvider.overrideWithValue(view),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await settle(tester);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await settle(tester);
  }

  /// The Intern template with ₱700 × 20 workdays in 2026-11, and ₱1,760 of
  /// commute logged on its first day: the PRD 6.5 reference case. Without
  /// [commute] nothing is logged. One write per run.
  Future<void> internReference(
    WidgetTester tester, {
    bool commute = true,
  }) async {
    useTallPhone(tester);
    await onboard(tester);
    final source = await run(
      tester,
      () async => (await db.select(db.incomeSourcesTable).get()).single,
    );
    await run(
      tester,
      () => data
          .read(periodIncomeRepositoryProvider)
          .setUnits('2026-11', source.id, 20),
    );
    if (commute) {
      await addExpense(tester, 'Commute', 176000, DateTime.utc(2026, 11, 3));
    }
  }

  Future<void> addExpense(
    WidgetTester tester,
    String categoryName,
    int minor,
    DateTime on,
  ) async {
    final id = await categoryId(tester, categoryName);
    await run(
      tester,
      () => data
          .read(transactionRepositoryProvider)
          .add(
            type: TransactionType.expense,
            amount: Money(minor),
            occurredOn: on,
            categoryId: id,
          ),
    );
    await settle(tester);
  }

  /// The one amount inside [parent].
  static String amountIn(WidgetTester tester, Finder parent) {
    final text = tester.widget<MoneyText>(
      find.descendant(of: parent, matching: find.byType(MoneyText)),
    );
    return text.formatter.format(text.money);
  }

  /// The amount on the KPI card labelled [label].
  static String kpi(WidgetTester tester, String label) =>
      amountIn(tester, find.widgetWithText(KpiCard, label));

  /// The amount on [category]'s row in "Where it went".
  static String went(WidgetTester tester, String category) =>
      amountIn(tester, find.widgetWithText(WhereItWentRow, category));

  /// The Balance card's income and expenses.
  static ({String income, String expenses}) balance(WidgetTester tester) {
    final card = tester.widget<BalanceCard>(find.byType(BalanceCard));
    return (
      income: card.formatter.format(card.balance.income),
      expenses: card.formatter.format(card.balance.expenses),
    );
  }
}
