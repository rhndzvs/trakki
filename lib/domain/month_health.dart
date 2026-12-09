import 'budget_issue.dart';
import 'month_budget.dart';
import 'month_inputs.dart';

/// The single most important thing to say about a month, for list badges.
enum MonthHealth {
  /// Percentages add up to more than 100.
  needsFixing,

  /// No daily rate yet, so there is no allowance to plan with.
  needsDailyRate,

  /// Commute, Wants or Family Support is over budget.
  overBudget,

  /// Wants or Family Support is above 90% of budget.
  nearLimit,

  /// Nothing needs attention.
  onTrack,
}

/// Picks the most urgent status, in the order of [MonthHealth].
MonthHealth monthHealthOf(MonthInputs inputs, MonthBudget budget) {
  bool has(IssueType type) => budget.issues.any((i) => i.type == type);

  if (has(IssueType.overAllocated)) return MonthHealth.needsFixing;
  if (inputs.dailyRate == null) return MonthHealth.needsDailyRate;
  if (has(IssueType.overBudget) || has(IssueType.commuteOverBudget)) {
    return MonthHealth.overBudget;
  }
  if (has(IssueType.nearLimit)) return MonthHealth.nearLimit;
  return MonthHealth.onTrack;
}
