import '../calendar.dart';
import '../month_span.dart';
import 'category.dart';
import 'clock.dart';
import 'id_generator.dart';
import 'month_ref.dart';
import 'plan.dart';
import 'plan_month.dart';

/// The days of [month] that fall inside [plan]. The first and last months
/// are usually partial. A month outside the plan (kept after the dates
/// changed) gets its full calendar month.
MonthSpan planMonthSpan(Plan plan, MonthRef month) {
  final first = month.firstDay;
  final last = month.lastDay;
  final end = plan.endDate;
  final start = first.isBefore(plan.startDate) ? plan.startDate : first;
  final stop = end != null && last.isAfter(end) ? end : last;
  if (stop.isBefore(start)) {
    return MonthSpan(
      year: month.year,
      month: month.month,
      start: first,
      end: last,
    );
  }
  return MonthSpan(
    year: month.year,
    month: month.month,
    start: start,
    end: stop,
  );
}

/// Whether [month] overlaps the plan's dates.
bool isMonthInPlan(Plan plan, MonthRef month) {
  final end = plan.endMonth;
  if (plan.endDate != null && plan.endDate!.isBefore(plan.startDate)) {
    return false;
  }
  return month >= plan.startMonth && (end == null || month <= end);
}

/// The last month that should exist: the end month when there is an end
/// date, otherwise the later of the start month and the current month.
MonthRef lastPlanMonth(Plan plan, DateTime today) =>
    plan.endMonth ?? MonthRef.later(plan.startMonth, MonthRef.of(today));

/// Every month that should exist for [plan] on [today], oldest first.
/// Empty when the end date is before the start date.
List<MonthRef> planMonths(Plan plan, DateTime today) {
  final first = plan.startMonth;
  final last = lastPlanMonth(plan, today);
  if (plan.endDate != null && plan.endDate!.isBefore(plan.startDate)) {
    return const [];
  }
  return [for (var m = first; m <= last; m = m + 1) m];
}

/// What to do with stored months for [plan] on [today].
class PlanMonthReconciliation {
  const PlanMonthReconciliation({
    required this.toCreate,
    required this.outsidePlan,
  });

  /// Months that should exist but have no stored record yet, oldest first.
  /// This is also the backfill after the app was not opened for a while.
  final List<MonthRef> toCreate;

  /// Stored months now outside the plan's dates. They are kept, never
  /// deleted automatically; the UI flags them.
  final List<MonthRef> outsidePlan;
}

PlanMonthReconciliation reconcilePlanMonths({
  required Plan plan,
  required Iterable<MonthRef> existing,
  required DateTime today,
}) {
  final stored = existing.toSet();
  return PlanMonthReconciliation(
    toCreate: [
      for (final m in planMonths(plan, today))
        if (!stored.contains(m)) m,
    ],
    outsidePlan: [
      for (final m in stored)
        if (!isMonthInPlan(plan, m)) m,
    ]..sort(),
  );
}

/// A category's starting values for a month: its default percentage or
/// amount, and 0 days for per-day categories.
MonthCategoryInput defaultCategoryInput({
  required Category category,
  required String monthId,
  required String id,
  required int now,
}) => MonthCategoryInput(
  id: id,
  monthId: monthId,
  categoryId: category.id,
  pct: switch (category.rule) {
    SavingsRule(:final defaultPct) ||
    PercentRule(:final defaultPct) => defaultPct,
    _ => null,
  },
  amount: switch (category.rule) {
    FixedAmountRule(:final defaultAmount) => defaultAmount,
    _ => null,
  },
  days: category.kind == CategoryKind.perDay ? 0 : null,
  createdAt: now,
  updatedAt: now,
);

/// A new month for [plan], starting from the plan's defaults, weekdays as
/// workdays, and every category active in that month.
PlanMonth newPlanMonth({
  required Plan plan,
  required MonthRef month,
  required Iterable<Category> categories,
  required IdGenerator ids,
  required Clock clock,
}) {
  final span = planMonthSpan(plan, month);
  final now = clock.nowMillis;
  final id = ids.newId();
  final active = [
    for (final c in categories)
      if (c.isActiveIn(month)) c,
  ]..sort((a, b) => a.position.compareTo(b.position));
  return PlanMonth(
    id: id,
    planId: plan.id,
    year: month.year,
    month: month.month,
    incomeMode: plan.incomeMode,
    monthlyIncome: plan.defaultMonthlyIncome,
    dailyRate: plan.defaultDailyRate,
    workdays: countWeekdays(span.start, span.end),
    inputs: [
      for (final c in active)
        defaultCategoryInput(
          category: c,
          monthId: id,
          id: ids.newId(),
          now: now,
        ),
    ],
    createdAt: now,
    updatedAt: now,
  );
}

/// The months to create so [existing] covers [plan] on [today]: missing
/// months in the plan, including any skipped while the app was closed.
List<PlanMonth> backfillPlanMonths({
  required Plan plan,
  required Iterable<PlanMonth> existing,
  required Iterable<Category> categories,
  required DateTime today,
  required IdGenerator ids,
  required Clock clock,
}) {
  final missing = reconcilePlanMonths(
    plan: plan,
    existing: existing.map((m) => m.ref),
    today: today,
  ).toCreate;
  return [
    for (final m in missing)
      newPlanMonth(
        plan: plan,
        month: m,
        categories: categories,
        ids: ids,
        clock: clock,
      ),
  ];
}
