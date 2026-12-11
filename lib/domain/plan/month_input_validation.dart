import 'percentages.dart';
import 'plan_month.dart';
import 'sync_record.dart';

/// Why a month's values can't be saved. Percentages over 100% in total are
/// not a problem here: that month saves and shows the over-allocation error.
enum MonthInputProblem {
  negativeAmount,

  /// Workdays below 0 or above the days in the month.
  workdaysOutOfRange,

  /// A category's days below 0 or above the days in the month.
  daysOutOfRange,

  /// A single percentage below 0% or above 100%.
  percentOutOfRange,
}

/// Checks every value of [month] and its live category inputs.
Set<MonthInputProblem> validatePlanMonth(PlanMonth month) {
  final maxDays = month.ref.dayCount;
  final live = month.inputs.where((i) => !i.isDeleted);
  bool negative(int? v) => v != null && v < 0;
  bool outOfDays(int? v) => v != null && (v < 0 || v > maxDays);

  return {
    if (negative(month.monthlyIncome) ||
        negative(month.dailyRate) ||
        live.any((i) => negative(i.amount)))
      MonthInputProblem.negativeAmount,
    if (outOfDays(month.workdays)) MonthInputProblem.workdaysOutOfRange,
    if (live.any((i) => outOfDays(i.days))) MonthInputProblem.daysOutOfRange,
    if (live.any((i) => i.pct != null && !isPercentInRange(i.pct!)))
      MonthInputProblem.percentOutOfRange,
  };
}
