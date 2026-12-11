import '../../domain/plan/plan_domain.dart';
import '../formatters/formatters.dart';
import 'validation_messages.dart';

/// Plain-language text for budget issues: what happened ([headline]) and
/// what to do ([nextStep]). Shown in the alert banner style on a month.
/// [result] is the issue's month, which names its category.
abstract final class IssueMessages {
  /// Both parts as one sentence pair.
  static String of(PlanIssue issue, MonthResult result) {
    final next = nextStep(issue, result);
    final head = headline(issue, result);
    return next == null ? head : '$head $next';
  }

  /// The category's name as the user typed it, or '' for plan-wide issues.
  static String nameOf(PlanIssue issue, MonthResult result) {
    final id = issue.categoryId;
    return id == null ? '' : result[id]?.category.name ?? '';
  }

  static String headline(PlanIssue issue, MonthResult result) {
    final amount = Formatters.currency(issue.amount ?? 0);
    final name = nameOf(issue, result);
    return switch (issue.type) {
      // Already says what to do; kept as one message.
      PlanIssueType.overAllocated => ValidationMessages.overAllocated(
        issue.amount ?? 0,
      ),
      PlanIssueType.fixedCostsTooHigh =>
        'Fixed costs are $amount more than your income.',
      PlanIssueType.capExceeded ||
      PlanIssueType.overBudget => '$name is $amount over budget.',
      PlanIssueType.nearLimit => '$name has used over 90% of its budget.',
    };
  }

  /// The next step, or null when [headline] already includes it.
  static String? nextStep(PlanIssue issue, MonthResult result) {
    final name = nameOf(issue, result);
    return switch (issue.type) {
      PlanIssueType.overAllocated => null,
      PlanIssueType.fixedCostsTooHigh =>
        'Lower a fixed amount or add more income.',
      PlanIssueType.capExceeded =>
        'Fewer onsite days would bring it back, or the extra comes out of '
            'your other spending.',
      PlanIssueType.overBudget =>
        'Try to hold back on $name for the rest of the month.',
      PlanIssueType.nearLimit => 'Spend carefully for the rest of the month.',
    };
  }
}
