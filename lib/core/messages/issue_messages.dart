import '../../domain/domain.dart';
import '../formatters/formatters.dart';
import 'validation_messages.dart';

/// Plain-language text for budget issues: what happened and what to do.
abstract final class IssueMessages {
  static String of(BudgetIssue issue) {
    final amount = Formatters.currency(issue.amount ?? 0);
    final name = issue.category?.label ?? '';
    return switch (issue.type) {
      IssueType.overAllocated => ValidationMessages.overAllocated(
        issue.amount ?? 0,
      ),
      IssueType.commuteOverBudget =>
        'Commute is $amount over budget. Fewer onsite days would bring it '
            'back, or the extra comes out of your other spending.',
      IssueType.overBudget =>
        '$name is $amount over budget. Try to hold back on $name for the '
            'rest of the month.',
      IssueType.nearLimit =>
        '$name has used over 90% of its budget. Spend carefully for the '
            'rest of the month.',
    };
  }
}
