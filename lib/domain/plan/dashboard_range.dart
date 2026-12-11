import 'month_ref.dart';
import 'plan.dart';

/// Which months the Dashboard totals cover.
class DashboardRange {
  const DashboardRange.wholePlan() : from = null, to = null;

  const DashboardRange.months({
    required MonthRef this.from,
    required MonthRef this.to,
  });

  /// Both null for the whole plan.
  final MonthRef? from;
  final MonthRef? to;

  bool get isWholePlan => from == null;

  /// The whole plan counts every stored month, including months kept after
  /// the dates moved, so the totals match the Months screen.
  bool contains(MonthRef month) =>
      isWholePlan || (month >= from! && month <= to!);

  @override
  bool operator ==(Object other) =>
      other is DashboardRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() =>
      isWholePlan ? 'DashboardRange(whole plan)' : 'DashboardRange($from–$to)';
}

/// How many months an open-ended plan's Dashboard covers.
const openPlanRangeMonths = 6;

/// The whole plan when it has an end date. Otherwise the last 6 months up
/// to the current month, or up to the start month while the plan has not
/// started yet.
DashboardRange dashboardRange(Plan plan, DateTime today) {
  if (plan.endDate != null) return const DashboardRange.wholePlan();
  final to = MonthRef.later(plan.startMonth, MonthRef.of(today));
  return DashboardRange.months(from: to + (1 - openPlanRangeMonths), to: to);
}
