import 'category.dart';

/// How a category is doing against its budget.
enum BudgetStatus {
  /// Spending is within budget, at most 90% used.
  onTrack,

  /// Spending is above 90% of budget but not over it.
  nearLimit,

  /// Spending is above budget.
  overBudget,

  /// Savings reached or passed its goal (good).
  goalReached,

  /// Savings has not reached its goal yet (neutral, not a warning).
  belowGoal,
}

enum IssueSeverity { error, warning }

enum IssueType {
  /// Savings + Wants + Family percentages add up to more than 100.
  overAllocated,

  /// Onsite commute cost is more than the commute budget.
  commuteOverBudget,

  /// Wants or Family Support spending is above its budget.
  overBudget,

  /// Wants or Family Support spending is above 90% of its budget.
  nearLimit,
}

/// A problem to show the user. The UI turns this into plain-language text.
class BudgetIssue {
  const BudgetIssue(this.type, {this.category, this.amount});

  final IssueType type;
  final BudgetCategory? category;

  /// Context for the message, in centavos: the amount over budget, or for
  /// [IssueType.overAllocated] the total in hundredths of a percent.
  final int? amount;

  IssueSeverity get severity => type == IssueType.overAllocated
      ? IssueSeverity.error
      : IssueSeverity.warning;

  @override
  bool operator ==(Object other) =>
      other is BudgetIssue &&
      other.type == type &&
      other.category == category &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(type, category, amount);

  @override
  String toString() => 'BudgetIssue($type, $category, $amount)';
}

/// Budget, actual and status for one category.
class CategoryBudget {
  const CategoryBudget({
    required this.category,
    required this.budget,
    required this.actual,
    required this.status,
  });

  final BudgetCategory category;
  final int budget;
  final int actual;
  final BudgetStatus status;

  /// Left to spend (or, for Savings, left to reach the goal). Negative when
  /// over budget.
  int get remaining => budget - actual;
}

/// Every calculated figure for one month. All money is centavos.
class MonthBudget {
  const MonthBudget({
    required this.monthlyAllowance,
    required this.commuteBudget,
    required this.distributable,
    required this.savingsBase,
    required this.unallocated,
    required this.categories,
    required this.issues,
  });

  final int monthlyAllowance;
  final int commuteBudget;

  /// Allowance minus the commute budget; the base for the percentages.
  final int distributable;

  /// Savings before the leftover is added.
  final int savingsBase;

  /// Distributable minus the three percentage budgets. Negative when
  /// over-allocated. Any positive amount is added to Savings.
  final int unallocated;

  final Map<BudgetCategory, CategoryBudget> categories;
  final List<BudgetIssue> issues;

  CategoryBudget operator [](BudgetCategory c) => categories[c]!;

  bool get hasErrors => issues.any((i) => i.severity == IssueSeverity.error);
}
