import 'month_ref.dart';
import 'plan_month_view.dart';
import 'plan_split.dart';

/// [views] sorted oldest first.
List<PlanMonthView> sortedPlanMonths(Iterable<PlanMonthView> views) =>
    [...views]..sort((a, b) => a.ref.compareTo(b.ref));

/// Which of [months] (oldest first) to show when nothing was picked: the
/// current month if it is inside the plan, otherwise the nearest plan month
/// (the earlier one on a tie). Months kept outside the plan are used only
/// when there is nothing else. Returns -1 for an empty list.
int defaultPlanMonthIndex(List<PlanMonthView> months, DateTime today) {
  if (months.isEmpty) return -1;
  final inside = [
    for (var i = 0; i < months.length; i++)
      if (months[i].insidePlan) i,
  ];
  final candidates = inside.isNotEmpty
      ? inside
      : [for (var i = 0; i < months.length; i++) i];

  final now = MonthRef.of(today);
  int distance(int i) => months[i].ref.monthsAfter(now).abs();

  var best = candidates.first;
  for (final i in candidates.skip(1)) {
    if (distance(i) < distance(best)) best = i;
  }
  return best;
}

/// The month to show: [picked] if it still exists, otherwise the default.
int selectedPlanMonthIndex(
  List<PlanMonthView> months,
  DateTime today,
  MonthRef? picked,
) {
  if (picked != null) {
    final i = months.indexWhere((m) => m.ref == picked);
    if (i >= 0) return i;
  }
  return defaultPlanMonthIndex(months, today);
}

/// The month the Dashboard donut shows, and its neighbors for switching.
class PlanMonthChoice {
  const PlanMonthChoice({required this.months, required this.index});

  /// Every stored month, oldest first.
  final List<PlanMonthView> months;
  final int index;

  PlanMonthView get month => months[index];
  PlanSplit get split => planSplitOf(month.result);

  PlanMonthView? get previous => index > 0 ? months[index - 1] : null;
  PlanMonthView? get next =>
      index < months.length - 1 ? months[index + 1] : null;
}

/// The month to show from [views] in any order, or null when there are none.
PlanMonthChoice? choosePlanMonth(
  Iterable<PlanMonthView> views,
  DateTime today,
  MonthRef? picked,
) {
  final months = sortedPlanMonths(views);
  if (months.isEmpty) return null;
  return PlanMonthChoice(
    months: months,
    index: selectedPlanMonthIndex(months, today, picked),
  );
}

/// Which of [months] (oldest first) a new entry starts on: the month on
/// screen ([openMonthId]) when there is one, otherwise the default month.
int quickAddPlanMonthIndex(
  List<PlanMonthView> months,
  DateTime today, {
  String? openMonthId,
}) {
  if (openMonthId != null) {
    final i = months.indexWhere((m) => m.month.id == openMonthId);
    if (i >= 0) return i;
  }
  return defaultPlanMonthIndex(months, today);
}

/// The category a new entry in [view] starts on: the last used one if it
/// takes entries in that month, otherwise the first that does. Null when
/// the month has no itemized category.
String? quickAddCategoryId(PlanMonthView view, String? lastUsedId) {
  final itemized = [
    for (final c in view.result.categories)
      if (c.category.kind.isItemized) c.category.id,
  ];
  if (lastUsedId != null && itemized.contains(lastUsedId)) return lastUsedId;
  return itemized.firstOrNull;
}
