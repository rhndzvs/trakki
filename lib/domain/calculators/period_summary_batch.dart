import '../models/allocation.dart';
import '../models/budget_period.dart';
import '../models/category.dart';
import '../models/income_source.dart';
import '../models/period_budget.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';
import 'period_categories.dart';
import 'period_summary.dart';
import 'period_summary_calculator.dart';

/// One period's Budget-screen result.
class PeriodResult {
  const PeriodResult({
    required this.period,
    required this.summary,
    required this.transactionCount,
  });

  final BudgetPeriod period;
  final PeriodSummary summary;

  /// Live transactions (income and expense) dated in the period.
  final int transactionCount;

  /// A period counts on the dashboard only when it has income or at least
  /// one transaction. Empty months (created by browsing) do not.
  bool get isActive => summary.totalIncome.isPositive || transactionCount > 0;
}

/// Builds one [PeriodSummary] per period from rows loaded for many periods
/// at once. Each period goes through exactly the path the Budget screen
/// uses (`PeriodCategories.forPeriod`, then `PeriodSummaryCalculator`), so
/// the dashboard and Budget can never disagree.
abstract final class PeriodSummaryBatch {
  /// [periods] in order. The row lists may hold any periods; each period
  /// only sees its own rows. [categories] and [sources] are all of them,
  /// archived included.
  static List<PeriodResult> build({
    required List<BudgetPeriod> periods,
    required DateTime today,
    required List<Category> categories,
    required List<IncomeSource> sources,
    required List<Allocation> allocations,
    required List<PeriodIncome> periodIncomes,
    required List<PeriodBudget> periodBudgets,
    required List<Transaction> transactions,
  }) {
    final allocationsByKey = <String, List<Allocation>>{};
    for (final a in allocations) {
      (allocationsByKey[a.periodKey] ??= []).add(a);
    }
    final incomesByKey = <String, List<PeriodIncome>>{};
    for (final p in periodIncomes) {
      (incomesByKey[p.periodKey] ??= []).add(p);
    }
    final budgetByKey = {for (final b in periodBudgets) b.periodKey: b};

    return [
      for (final period in periods)
        _one(
          period: period,
          today: today,
          categories: categories,
          sources: sources,
          allocations: allocationsByKey[period.key] ?? const [],
          periodIncomes: incomesByKey[period.key] ?? const [],
          periodBudget: budgetByKey[period.key],
          transactions: [
            for (final t in transactions)
              if (period.contains(t.occurredOn)) t,
          ],
        ),
    ];
  }

  static PeriodResult _one({
    required BudgetPeriod period,
    required DateTime today,
    required List<Category> categories,
    required List<IncomeSource> sources,
    required List<Allocation> allocations,
    required List<PeriodIncome> periodIncomes,
    required PeriodBudget? periodBudget,
    required List<Transaction> transactions,
  }) => PeriodResult(
    period: period,
    transactionCount: transactions.length,
    summary: PeriodSummaryCalculator.calculate(
      period: period,
      today: today,
      categories: PeriodCategories.forPeriod(
        all: categories,
        periodKey: period.key,
        allocations: allocations,
        transactions: transactions,
      ),
      allocations: allocations,
      sources: sources,
      periodIncomes: periodIncomes,
      periodBudget: periodBudget,
      transactions: transactions,
    ),
  );
}
