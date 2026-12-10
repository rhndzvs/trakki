import 'budget_issue.dart';
import 'month_selection.dart';
import 'month_view.dart';

/// One budget issue worth showing at the top of the dashboard.
class DashboardAlert {
  const DashboardAlert({
    required this.month,
    required this.issue,
    required this.isCurrentMonth,
    this.percentUsed,
  });

  final MonthView month;
  final BudgetIssue issue;

  /// The month [issue] is in is the calendar month of "today".
  final bool isCurrentMonth;

  /// For [IssueType.nearLimit]: whole percent of the budget used, rounded
  /// down (so "above 90%" never reads as 91% when it is 90.4%).
  final int? percentUsed;

  /// Identifies this issue *and its numbers*. A dismissed alert stays hidden
  /// only while its key is unchanged, so it comes back when spending, the
  /// budget or the split changes.
  String get key {
    final c = issue.category;
    final figures = c == null
        ? '${issue.amount}'
        : '${month.budget[c].budget}:${month.budget[c].actual}';
    return '${month.span.key}|${issue.type.name}|${c?.name ?? '-'}|$figures';
  }
}

/// How urgent each issue type is, most urgent first.
int _rank(IssueType t) => switch (t) {
  IssueType.overAllocated => 0,
  IssueType.overBudget => 1,
  IssueType.commuteOverBudget => 2,
  IssueType.nearLimit => 3,
};

/// Every alert across [months], most urgent first.
///
/// Errors (a split over 100%) count in any month, since they still need
/// fixing. Spending warnings count only for the current month and later:
/// past months can't be acted on. Within the same urgency, the current
/// month comes first, then the nearest month.
List<DashboardAlert> dashboardAlerts(List<MonthView> months, DateTime today) {
  final now = monthOrdinal(today.year, today.month);
  final found = <(DashboardAlert, int)>[];

  for (final m in months) {
    final ordinal = monthOrdinal(m.record.year, m.record.month);
    for (final issue in m.budget.issues) {
      final isError = issue.severity == IssueSeverity.error;
      if (!isError && ordinal < now) continue;
      final c = issue.category;
      final cat = c == null ? null : m.budget[c];
      found.add((
        DashboardAlert(
          month: m,
          issue: issue,
          isCurrentMonth: ordinal == now,
          percentUsed: issue.type == IssueType.nearLimit && cat!.budget > 0
              ? cat.actual * 100 ~/ cat.budget
              : null,
        ),
        (ordinal - now).abs(),
      ));
    }
  }

  found.sort((a, b) {
    final byType = _rank(a.$1.issue.type).compareTo(_rank(b.$1.issue.type));
    if (byType != 0) return byType;
    final byDistance = a.$2.compareTo(b.$2);
    if (byDistance != 0) return byDistance;
    // A future month before a past one at the same distance.
    return b.$1.month.span.start.compareTo(a.$1.month.span.start);
  });
  return [for (final f in found) f.$1];
}

/// The most urgent alert not in [dismissed], or null.
DashboardAlert? topAlert(List<DashboardAlert> alerts, Set<String> dismissed) {
  for (final a in alerts) {
    if (!dismissed.contains(a.key)) return a;
  }
  return null;
}

/// The dismissed keys to keep after dismissing [alert]: keys of alerts that
/// no longer exist (their numbers changed) are dropped, so the set stays
/// small and a changed issue is never hidden.
Set<String> dismissAlert(
  Set<String> dismissed,
  List<DashboardAlert> current,
  DashboardAlert alert,
) {
  final live = {for (final a in current) a.key};
  return {...dismissed.where(live.contains), alert.key};
}
