import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../models/budget_period.dart';
import '../models/category.dart';
import '../models/income_source.dart';
import '../models/period_budget.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';
import 'budget_calculator.dart';
import 'category_status_calculator.dart';
import 'income_calculator.dart';
import 'period_summary.dart';

/// Combines the income, budget, and status calculators into one result, so
/// every number on the Budget screen comes from the same inputs.
///
/// Uses only what it is given. Callers filter out deleted rows and choose
/// which categories and sources to include.
abstract final class PeriodSummaryCalculator {
  static PeriodSummary calculate({
    required BudgetPeriod period,
    required DateTime today,
    required List<Category> categories,
    required List<Allocation> allocations,
    required List<IncomeSource> sources,
    required List<PeriodIncome> periodIncomes,
    required PeriodBudget? periodBudget,
    required List<Transaction> transactions,
  }) {
    final income = IncomeCalculator.totalIncome(
      period: period,
      sources: sources,
      periodIncomes: periodIncomes,
      transactions: transactions,
    );
    final allocatedTotal = BudgetCalculator.totalAllocated(
      period.key,
      allocations,
      income,
    );
    final isOver = BudgetCalculator.isOverAllocated(
      period.key,
      allocations,
      income,
    );
    final left = BudgetCalculator.displayUnallocated(
      BudgetCalculator.unallocated(income, allocatedTotal),
      isOverAllocated: isOver,
    );

    final sorted = [...categories]
      ..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
      });

    final lines = [
      for (final category in sorted)
        _line(
          category: category,
          period: period,
          today: today,
          categories: categories,
          allocations: allocations,
          income: income,
          periodBudget: periodBudget,
          transactions: transactions,
        ),
    ];

    // A source counts in a period only through its entry, and entries exist
    // only from its first to its last period. So a source that started
    // later (or ended earlier) shows no line here, archived or not.
    final incomeLines = [
      for (final source in sources)
        if (_hasEntry(source, period, periodIncomes))
          IncomeLine(
            source: source,
            entry: _entryFor(source, period, periodIncomes),
            income: IncomeCalculator.incomeForSource(
              source,
              period,
              periodIncomes,
            ),
          ),
    ];

    return PeriodSummary(
      totalIncome: income,
      incomeLines: incomeLines,
      oneOffIncome: IncomeCalculator.oneOffIncome(period, transactions),
      totalAllocated: allocatedTotal,
      unallocated: left,
      isOverAllocated: isOver,
      overAllocatedBy: BudgetCalculator.overAllocatedBy(
        period.key,
        allocations,
        income,
      ),
      lines: lines,
    );
  }

  static PeriodIncome? _entryFor(
    IncomeSource source,
    BudgetPeriod period,
    List<PeriodIncome> periodIncomes,
  ) {
    for (final entry in periodIncomes) {
      if (entry.incomeSourceId == source.id && entry.periodKey == period.key) {
        return entry;
      }
    }
    return null;
  }

  static bool _hasEntry(
    IncomeSource source,
    BudgetPeriod period,
    List<PeriodIncome> periodIncomes,
  ) => _entryFor(source, period, periodIncomes) != null;

  static CategoryLine _line({
    required Category category,
    required BudgetPeriod period,
    required DateTime today,
    required List<Category> categories,
    required List<Allocation> allocations,
    required Money income,
    required PeriodBudget? periodBudget,
    required List<Transaction> transactions,
  }) {
    final allocation = BudgetCalculator.allocationFor(
      category.id,
      period.key,
      allocations,
    );
    final allocated = allocation == null
        ? Money.zero
        : BudgetCalculator.allocatedAmount(allocation, income);
    final actual = CategoryStatusCalculator.actual(
      category: category,
      period: period,
      allocation: allocation,
      transactions: transactions,
    );

    if (category.kind == CategoryKind.savings) {
      final target = BudgetCalculator.savingsTarget(
        category: category,
        periodKey: period.key,
        categories: categories,
        allocations: allocations,
        totalIncome: income,
        periodBudget: periodBudget,
      );
      return CategoryLine(
        category: category,
        allocated: allocated,
        hasAllocation: allocation != null,
        target: target,
        actual: actual,
        remaining: CategoryStatusCalculator.remaining(target, actual),
        progressBasisPoints: CategoryStatusCalculator.progressBasisPoints(
          actual,
          target,
        ),
        status: CategoryStatusCalculator.savingsStatus(
          actual: actual,
          target: target,
          period: period,
          today: today,
        ),
      );
    }

    return CategoryLine(
      category: category,
      allocated: allocated,
      hasAllocation: allocation != null,
      actual: actual,
      remaining: CategoryStatusCalculator.remaining(allocated, actual),
      progressBasisPoints: CategoryStatusCalculator.progressBasisPoints(
        actual,
        allocated,
      ),
      status: CategoryStatusCalculator.spendingStatus(actual, allocated),
    );
  }
}
