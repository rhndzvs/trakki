import '../../domain/domain.dart';
import '../formatters/formatters.dart';
import 'validation_messages.dart';

/// Plain-language text for budget issues: what happened ([headline]) and
/// what to do ([nextStep]). Shown in the alert banner style on a month.
abstract final class IssueMessages {
  /// Both parts as one sentence pair.
  static String of(BudgetIssue issue) {
    final next = nextStep(issue);
    return next == null ? headline(issue) : '${headline(issue)} $next';
  }

  static String headline(BudgetIssue issue) {
    final amount = Formatters.currency(issue.amount ?? 0);
    final name = issue.category?.label ?? '';
    return switch (issue.type) {
      // Already says what to do; kept as one message.
      IssueType.overAllocated => ValidationMessages.overAllocated(
        issue.amount ?? 0,
      ),
      IssueType.commuteOverBudget => 'Commute is $amount over budget.',
      IssueType.overBudget => '$name is $amount over budget.',
      IssueType.nearLimit => '$name has used over 90% of its budget.',
    };
  }

  /// The next step, or null when [headline] already includes it.
  static String? nextStep(BudgetIssue issue) {
    final name = issue.category?.label ?? '';
    return switch (issue.type) {
      IssueType.overAllocated => null,
      IssueType.commuteOverBudget =>
        'Fewer onsite days would bring it back, or the extra comes out of '
            'your other spending.',
      IssueType.overBudget =>
        'Try to hold back on $name for the rest of the month.',
      IssueType.nearLimit => 'Spend carefully for the rest of the month.',
    };
  }
}
