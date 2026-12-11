import 'month_result.dart';

/// The single most important thing to say about a month, for list badges.
enum PlanMonthHealth {
  /// Percentages over 100%, or fixed costs above the income.
  needsFixing,

  /// No income entered yet, so there is nothing to plan with.
  needsIncome,

  /// A category is over budget (per-day caps included).
  overBudget,

  /// A percentage category is above 90% of its budget.
  nearLimit,

  /// Nothing needs attention.
  onTrack,
}

/// Picks the most urgent status, in the order of [PlanMonthHealth].
PlanMonthHealth planMonthHealth(MonthResult result) {
  bool has(PlanIssueType type) => result.issues.any((i) => i.type == type);

  if (result.hasErrors) return PlanMonthHealth.needsFixing;
  if (!result.incomeSet) return PlanMonthHealth.needsIncome;
  if (has(PlanIssueType.overBudget) || has(PlanIssueType.capExceeded)) {
    return PlanMonthHealth.overBudget;
  }
  if (has(PlanIssueType.nearLimit)) return PlanMonthHealth.nearLimit;
  return PlanMonthHealth.onTrack;
}
