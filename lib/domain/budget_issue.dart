import 'budget_category.dart';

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
