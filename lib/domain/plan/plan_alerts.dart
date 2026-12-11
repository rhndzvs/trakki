import 'month_ref.dart';
import 'month_result.dart';
import 'plan_month_view.dart';

/// One issue worth showing at the top of the Dashboard.
class PlanAlert {
  const PlanAlert({
    required this.view,
    required this.issue,
    required this.isCurrentMonth,
    this.percentUsed,
  });

  final PlanMonthView view;
  final PlanIssue issue;

  /// The issue is in the calendar month of "today".
  final bool isCurrentMonth;

  /// For [PlanIssueType.nearLimit]: whole percent of the budget used,
  /// rounded down (so 90.4% never reads as 91%).
  final int? percentUsed;

  /// Identifies this issue and its numbers. A dismissed alert stays hidden
  /// only while its key is unchanged, so it comes back when spending, the
  /// budget or the split changes.
  String get key {
    final id = issue.categoryId;
    final c = id == null ? null : view.result[id];
    final figures = c == null ? '${issue.amount}' : '${c.budget}:${c.actual}';
    return '${view.ref.key}|${issue.type.name}|${id ?? '-'}|$figures';
  }
}

/// How urgent each issue type is, most urgent first.
int _rank(PlanIssueType t) => switch (t) {
  PlanIssueType.overAllocated || PlanIssueType.fixedCostsTooHigh => 0,
  PlanIssueType.overBudget => 1,
  PlanIssueType.capExceeded => 2,
  PlanIssueType.nearLimit => 3,
};

/// Every alert across [views], most urgent first.
///
/// Errors count in any month, since they still need fixing. Spending
/// warnings count only in the current month and later: past months can't
/// be acted on. Within the same urgency the nearest month comes first, and
/// a later month before an earlier one at the same distance.
List<PlanAlert> planAlerts(Iterable<PlanMonthView> views, DateTime today) {
  final now = MonthRef.of(today);
  final found = <(PlanAlert, int, int)>[];
  var order = 0;

  for (final v in views) {
    for (final issue in v.result.issues) {
      final isError = issue.severity == PlanIssueSeverity.error;
      if (!isError && v.ref < now) continue;
      final id = issue.categoryId;
      final c = id == null ? null : v.result[id];
      found.add((
        PlanAlert(
          view: v,
          issue: issue,
          isCurrentMonth: v.ref == now,
          percentUsed: issue.type == PlanIssueType.nearLimit && c!.budget > 0
              ? c.actual * 100 ~/ c.budget
              : null,
        ),
        v.ref.monthsAfter(now).abs(),
        order++,
      ));
    }
  }

  found.sort((a, b) {
    final byType = _rank(a.$1.issue.type).compareTo(_rank(b.$1.issue.type));
    if (byType != 0) return byType;
    final byDistance = a.$2.compareTo(b.$2);
    if (byDistance != 0) return byDistance;
    final byMonth = b.$1.view.ref.compareTo(a.$1.view.ref);
    if (byMonth != 0) return byMonth;
    return a.$3.compareTo(b.$3); // keeps a month's own issue order
  });
  return [for (final f in found) f.$1];
}

/// The most urgent alert not in [dismissed], or null.
PlanAlert? topPlanAlert(List<PlanAlert> alerts, Set<String> dismissed) {
  for (final a in alerts) {
    if (!dismissed.contains(a.key)) return a;
  }
  return null;
}

/// The dismissed keys to keep after dismissing [alert]. Keys of alerts that
/// no longer exist are dropped, so a changed issue is never hidden.
Set<String> dismissPlanAlert(
  Set<String> dismissed,
  List<PlanAlert> current,
  PlanAlert alert,
) {
  final live = {for (final a in current) a.key};
  return {...dismissed.where(live.contains), alert.key};
}
