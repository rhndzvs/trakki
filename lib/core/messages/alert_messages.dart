import '../../domain/plan/plan_domain.dart';
import '../formatters/formatters.dart';
import 'issue_messages.dart';

/// Plain-language text for the dashboard alert: what happened, then a short
/// next step.
abstract final class AlertMessages {
  /// "this month", or "in December" for another month.
  static String _when(PlanAlert a) => a.isCurrentMonth
      ? 'this month'
      : 'in ${Formatters.monthName(a.view.span.start)}';

  static String headline(PlanAlert a) {
    final issue = a.issue;
    final name = IssueMessages.nameOf(issue, a.view.result);
    final amount = Formatters.currency(issue.amount ?? 0);
    return switch (issue.type) {
      PlanIssueType.overAllocated =>
        'Your budget split adds up to '
            '${Formatters.percent((issue.amount ?? 0) / 100)} ${_when(a)}.',
      PlanIssueType.fixedCostsTooHigh =>
        'Fixed costs are $amount more than your income ${_when(a)}.',
      PlanIssueType.overBudget ||
      PlanIssueType.capExceeded => '$name is $amount over budget ${_when(a)}.',
      PlanIssueType.nearLimit =>
        '$name spending is ${a.percentUsed}% of budget ${_when(a)}.',
    };
  }

  static String nextStep(PlanAlert a) {
    final name = IssueMessages.nameOf(a.issue, a.view.result);
    return switch (a.issue.type) {
      PlanIssueType.overAllocated =>
        'Lower one category so the total is 100% or less.',
      PlanIssueType.fixedCostsTooHigh =>
        'Lower a fixed amount or add more income.',
      PlanIssueType.overBudget =>
        'Hold back on $name for the rest of the month.',
      PlanIssueType.capExceeded =>
        'Fewer onsite days would bring it back within budget.',
      PlanIssueType.nearLimit =>
        'Spend carefully on $name until the month ends.',
    };
  }

  /// Label for the button that opens the month the alert is about.
  static String openMonth(PlanAlert a) =>
      'Open ${Formatters.monthName(a.view.span.start)}';
}
