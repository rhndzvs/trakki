import 'budget_category.dart';
import 'month_view.dart';

/// One month's figures for the dashboard charts. Money is centavos.
class MonthTotals {
  const MonthTotals({
    required this.month,
    required this.allowance,
    required this.commute,
    required this.savings,
    required this.wants,
    required this.family,
    required this.savingsGoal,
    required this.cumulativeSavings,
    required this.cumulativeSavingsGoal,
  });

  /// First day of the month's span; used for labels.
  final DateTime month;
  final int allowance;

  /// Actual amounts.
  final int commute;
  final int savings;
  final int wants;
  final int family;

  /// This month's savings budget (its goal).
  final int savingsGoal;

  /// Running totals from the first month up to and including this one.
  final int cumulativeSavings;
  final int cumulativeSavingsGoal;

  /// Money spent: commute, wants and family support. Savings is not spent.
  int get expenses => commute + wants + family;
}

/// Budget and actual for one category over the whole internship.
class CategoryTotals {
  const CategoryTotals({
    required this.category,
    required this.budget,
    required this.actual,
  });

  final BudgetCategory category;
  final int budget;
  final int actual;
}

/// Totals and per-month series for the dashboard. Money is centavos.
class DashboardSummary {
  const DashboardSummary({required this.months, required this.categories});

  /// Oldest first.
  final List<MonthTotals> months;

  /// One per category, in [BudgetCategory.values] order.
  final List<CategoryTotals> categories;

  int get totalAllowance => months.fold(0, (s, m) => s + m.allowance);
  int get totalCommute => _actual(BudgetCategory.commute);
  int get totalSavings => _actual(BudgetCategory.savings);
  int get totalWants => _actual(BudgetCategory.wants);
  int get totalFamily => _actual(BudgetCategory.familySupport);

  int _actual(BudgetCategory c) =>
      categories.firstWhere((t) => t.category == c).actual;

  bool get hasAllowance => months.any((m) => m.allowance > 0);
  bool get hasExpenses => months.any((m) => m.expenses > 0);
  bool get hasSavingsProgress =>
      months.any((m) => m.savings > 0 || m.savingsGoal > 0);
  bool get hasBudgets => categories.any((c) => c.budget > 0 || c.actual > 0);
}

/// Adds up every month. All stored months count, including any kept after
/// the internship dates moved away from them, so the totals always match
/// what the Months screen lists.
DashboardSummary summarizeMonths(List<MonthView> views) {
  final sorted = [...views]
    ..sort(
      (a, b) => (a.record.year * 12 + a.record.month).compareTo(
        b.record.year * 12 + b.record.month,
      ),
    );

  var savedSoFar = 0;
  var goalSoFar = 0;
  final months = <MonthTotals>[];
  for (final v in sorted) {
    final b = v.budget;
    final saved = b[BudgetCategory.savings].actual;
    final goal = b[BudgetCategory.savings].budget;
    savedSoFar += saved;
    goalSoFar += goal;
    months.add(
      MonthTotals(
        month: v.span.start,
        allowance: b.monthlyAllowance,
        commute: b[BudgetCategory.commute].actual,
        savings: saved,
        wants: b[BudgetCategory.wants].actual,
        family: b[BudgetCategory.familySupport].actual,
        savingsGoal: goal,
        cumulativeSavings: savedSoFar,
        cumulativeSavingsGoal: goalSoFar,
      ),
    );
  }

  return DashboardSummary(
    months: months,
    categories: [
      for (final c in BudgetCategory.values)
        CategoryTotals(
          category: c,
          budget: sorted.fold(0, (s, v) => s + v.budget[c].budget),
          actual: sorted.fold(0, (s, v) => s + v.budget[c].actual),
        ),
    ],
  );
}
