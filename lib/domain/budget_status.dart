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
