import '../budget_status.dart';
import 'category.dart';

enum PlanIssueSeverity { error, warning }

enum PlanIssueType {
  /// Percentages (Savings included) add up to more than 100%.
  overAllocated,

  /// Fixed amounts add up to more than the income (only once income is set).
  fixedCostsTooHigh,

  /// A percentage or fixed category's spending is above its budget.
  overBudget,

  /// A per-day category's computed cost is above its budget.
  capExceeded,

  /// A percentage category's spending is above 90% of its budget.
  nearLimit;

  PlanIssueSeverity get severity =>
      this == overAllocated || this == fixedCostsTooHigh
      ? PlanIssueSeverity.error
      : PlanIssueSeverity.warning;
}

/// A problem to show the user. The UI turns it into plain-language text.
class PlanIssue {
  const PlanIssue(this.type, {this.categoryId, this.amount});

  final PlanIssueType type;
  final String? categoryId;

  /// Context for the message: centavos over budget or over the income, or
  /// for [PlanIssueType.overAllocated] the percentage total in hundredths.
  final int? amount;

  PlanIssueSeverity get severity => type.severity;

  @override
  bool operator ==(Object other) =>
      other is PlanIssue &&
      other.type == type &&
      other.categoryId == categoryId &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(type, categoryId, amount);

  @override
  String toString() => 'PlanIssue($type, $categoryId, $amount)';
}

/// Budget, actual and status for one category in one month. Centavos.
class CategoryResult {
  const CategoryResult({
    required this.category,
    required this.budget,
    required this.actual,
    required this.status,
  });

  final Category category;
  final int budget;
  final int actual;
  final BudgetStatus status;

  /// Left to spend (for Savings, left to reach the goal). Negative when over.
  int get remaining => budget - actual;
}

/// Every calculated figure for one month. All money is centavos.
class MonthResult {
  const MonthResult({
    required this.income,
    required this.incomeSet,
    required this.fixedTotal,
    required this.distributable,
    required this.savingsBase,
    required this.unallocated,
    required this.percentTotal,
    required this.categories,
    required this.issues,
  });

  final int income;
  final bool incomeSet;

  /// Sum of the fixed-amount categories.
  final int fixedTotal;

  /// What is left after fixed and per-day costs; the base for percentages.
  final int distributable;

  /// Savings before the leftover is added.
  final int savingsBase;

  /// Distributable minus every percentage budget. Negative when
  /// over-allocated. Any positive amount is added to Savings.
  final int unallocated;

  /// Sum of the month's percentages, in hundredths.
  final int percentTotal;

  /// The month's categories, in position order.
  final List<CategoryResult> categories;

  /// Errors first, then warnings in category order.
  final List<PlanIssue> issues;

  /// The result for [categoryId], or null when it is not in this month.
  CategoryResult? operator [](String categoryId) =>
      categories.where((c) => c.category.id == categoryId).firstOrNull;

  CategoryResult? get savings => categories
      .where((c) => c.category.kind == CategoryKind.savings)
      .firstOrNull;

  bool get hasErrors =>
      issues.any((i) => i.severity == PlanIssueSeverity.error);

  /// What is still unspent in the percentage categories. Savings, fixed and
  /// per-day categories never count. Negative when spending is over those
  /// budgets in total.
  int get leftToSpend => categories
      .where((c) => c.category.kind == CategoryKind.percent)
      .fold(0, (sum, c) => sum + c.remaining);
}
