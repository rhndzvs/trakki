import 'budget_category.dart';
import 'budget_status.dart';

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
