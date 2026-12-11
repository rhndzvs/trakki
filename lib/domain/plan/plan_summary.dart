import '../budget_status.dart';
import 'category.dart';
import 'dashboard_range.dart';
import 'month_ref.dart';
import 'percentages.dart';
import 'plan_calculator.dart';
import 'plan_month_view.dart';

/// One month's figures for the Dashboard charts. Money is centavos.
class PlanMonthTotals {
  const PlanMonthTotals({
    required this.month,
    required this.income,
    required this.saved,
    required this.savingsGoal,
    required this.spentByCategory,
    required this.cumulativeSaved,
    required this.cumulativeSavingsGoal,
  });

  final MonthRef month;
  final int income;

  /// Savings actual and budget (its goal).
  final int saved;
  final int savingsGoal;

  /// Actual per non-savings category id, for the stacked expenses chart.
  final Map<String, int> spentByCategory;

  /// Running totals from the first month in range up to this one.
  final int cumulativeSaved;
  final int cumulativeSavingsGoal;

  int get spent => spentByCategory.values.fold(0, (s, v) => s + v);
}

/// Budget and actual for one category over the range, for the By category
/// list. [status] follows the category's own rules on the totals.
class PlanCategoryTotals {
  const PlanCategoryTotals({
    required this.category,
    required this.budget,
    required this.actual,
  });

  final Category category;
  final int budget;
  final int actual;

  BudgetStatus get status => categoryStatus(category.kind, budget, actual);
}

/// Totals and per-month series for the Dashboard. Money is centavos.
class PlanSummary {
  const PlanSummary({
    required this.range,
    required this.months,
    required this.categories,
  });

  final DashboardRange range;

  /// Months in range, oldest first.
  final List<PlanMonthTotals> months;

  /// Every category that is part of a month in range (archived ones
  /// included), in position order.
  final List<PlanCategoryTotals> categories;

  int get totalIncome => months.fold(0, (s, m) => s + m.income);
  int get saved => months.fold(0, (s, m) => s + m.saved);

  /// Actual of every category except Savings, per-day costs included.
  int get spent => months.fold(0, (s, m) => s + m.spent);

  /// Saved ÷ income in hundredths of a percent, rounded down, or null
  /// without income.
  int? get savingsRate =>
      totalIncome > 0 ? saved * fullPercent ~/ totalIncome : null;

  bool get hasIncome => totalIncome > 0;
  bool get hasSpending => spent > 0;
  bool get hasSavingsProgress =>
      months.any((m) => m.saved > 0 || m.savingsGoal > 0);
}

/// Adds up the months of [views] that fall in [range].
PlanSummary summarizePlan({
  required DashboardRange range,
  required Iterable<PlanMonthView> views,
}) {
  final inRange = [
    for (final v in views)
      if (range.contains(v.ref)) v,
  ]..sort((a, b) => a.ref.compareTo(b.ref));

  var savedSoFar = 0;
  var goalSoFar = 0;
  final months = <PlanMonthTotals>[];
  final budgets = <String, int>{};
  final actuals = <String, int>{};
  final categories = <String, Category>{};

  for (final v in inRange) {
    final savings = v.result.savings;
    savedSoFar += savings?.actual ?? 0;
    goalSoFar += savings?.budget ?? 0;
    months.add(
      PlanMonthTotals(
        month: v.ref,
        income: v.result.income,
        saved: savings?.actual ?? 0,
        savingsGoal: savings?.budget ?? 0,
        spentByCategory: {
          for (final c in v.result.categories)
            if (c.category.kind != CategoryKind.savings)
              c.category.id: c.actual,
        },
        cumulativeSaved: savedSoFar,
        cumulativeSavingsGoal: goalSoFar,
      ),
    );
    for (final c in v.result.categories) {
      final id = c.category.id;
      categories[id] = c.category;
      budgets[id] = (budgets[id] ?? 0) + c.budget;
      actuals[id] = (actuals[id] ?? 0) + c.actual;
    }
  }

  final ordered = categories.values.toList()
    ..sort((a, b) => a.position.compareTo(b.position));
  return PlanSummary(
    range: range,
    months: months,
    categories: [
      for (final c in ordered)
        PlanCategoryTotals(
          category: c,
          budget: budgets[c.id]!,
          actual: actuals[c.id]!,
        ),
    ],
  );
}
