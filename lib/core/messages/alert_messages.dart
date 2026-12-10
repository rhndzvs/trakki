import '../../domain/domain.dart';
import '../formatters/formatters.dart';

/// Plain-language text for the dashboard alert: what happened, then a short
/// next step.
abstract final class AlertMessages {
  /// "this month", or "in December" for another month.
  static String _when(DashboardAlert a) => a.isCurrentMonth
      ? 'this month'
      : 'in ${Formatters.monthName(a.month.span.start)}';

  static String headline(DashboardAlert a) {
    final issue = a.issue;
    final name = issue.category?.label ?? '';
    final amount = Formatters.currency(issue.amount ?? 0);
    return switch (issue.type) {
      IssueType.overAllocated =>
        'Your budget split adds up to '
            '${Formatters.percent((issue.amount ?? 0) / 100)} ${_when(a)}.',
      IssueType.overBudget => '$name is $amount over budget ${_when(a)}.',
      IssueType.commuteOverBudget =>
        'Commute is $amount over budget ${_when(a)}.',
      IssueType.nearLimit =>
        '$name spending is ${a.percentUsed}% of budget ${_when(a)}.',
    };
  }

  static String nextStep(DashboardAlert a) {
    final name = a.issue.category?.label ?? '';
    return switch (a.issue.type) {
      IssueType.overAllocated =>
        'Lower one category so the total is 100% or less.',
      IssueType.overBudget => 'Hold back on $name for the rest of the month.',
      IssueType.commuteOverBudget =>
        'Fewer onsite days would bring it back within budget.',
      IssueType.nearLimit => 'Spend carefully on $name until the month ends.',
    };
  }

  /// Label for the button that opens the month the alert is about.
  static String openMonth(DashboardAlert a) =>
      'Open ${Formatters.monthName(a.month.span.start)}';
}
