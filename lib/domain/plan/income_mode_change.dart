import 'income_mode.dart';
import 'month_ref.dart';
import 'plan.dart';
import 'plan_month.dart';

/// The months to update when the plan's income mode becomes [mode]: the
/// current month and later switch to it; past months keep their mode.
/// A switched month with no value for the new mode takes the plan default.
List<PlanMonth> applyIncomeModeFrom({
  required Iterable<PlanMonth> months,
  required Plan plan,
  required IncomeMode mode,
  required MonthRef current,
  required int now,
}) => [
  for (final m in months)
    if (m.ref >= current && m.incomeMode != mode)
      m.copyWith(
        incomeMode: mode,
        monthlyIncome: () => m.monthlyIncome ?? plan.defaultMonthlyIncome,
        dailyRate: () => m.dailyRate ?? plan.defaultDailyRate,
        updatedAt: now,
      ),
];
