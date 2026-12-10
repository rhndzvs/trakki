import 'budget_category.dart';
import 'budget_issue.dart';
import 'category_budget.dart';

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

  /// What is still unspent in the two spending budgets, Wants and Family
  /// Support. Savings and commute are planned money, so they never count as
  /// spendable. Negative when spending is over those budgets in total.
  int get leftToSpend =>
      this[BudgetCategory.wants].remaining +
      this[BudgetCategory.familySupport].remaining;
}
