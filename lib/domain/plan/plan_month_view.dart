import '../month_span.dart';
import 'category.dart';
import 'month_ref.dart';
import 'month_result.dart';
import 'plan.dart';
import 'plan_calculator.dart';
import 'plan_entry.dart';
import 'plan_health.dart';
import 'plan_month.dart';
import 'plan_months.dart';
import 'sync_record.dart';

/// Everything a screen needs about one month: the record, its date span,
/// its live entries and the calculated result.
class PlanMonthView {
  const PlanMonthView({
    required this.month,
    required this.span,
    required this.entries,
    required this.result,
    required this.insidePlan,
  });

  final PlanMonth month;
  final MonthSpan span;

  /// Live entries of this month.
  final List<PlanEntry> entries;
  final MonthResult result;

  /// False for a month kept after the plan's dates moved away from it.
  final bool insidePlan;

  MonthRef get ref => month.ref;

  PlanMonthHealth get health => planMonthHealth(result);
}

/// Combines a stored month with its plan, the plan's categories and the
/// month's entries ([entries] may hold other months' entries too).
PlanMonthView buildPlanMonthView({
  required Plan plan,
  required Iterable<Category> categories,
  required PlanMonth month,
  required Iterable<PlanEntry> entries,
}) {
  final own = [
    for (final e in entries)
      if (e.monthId == month.id && !e.isDeleted) e,
  ];
  return PlanMonthView(
    month: month,
    span: planMonthSpan(plan, month.ref),
    insidePlan: isMonthInPlan(plan, month.ref),
    entries: own,
    result: calculatePlanMonth(
      month: month,
      categories: categories,
      entries: own,
    ),
  );
}
