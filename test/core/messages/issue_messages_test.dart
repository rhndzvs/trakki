import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/messages/issue_messages.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  test('each issue says what happened and what to do', () {
    expect(
      IssueMessages.of(
        const BudgetIssue(IssueType.overAllocated, amount: 11000),
      ),
      startsWith('Allocations total 110%.'),
    );
    expect(
      IssueMessages.of(
        const BudgetIssue(
          IssueType.commuteOverBudget,
          category: BudgetCategory.commute,
          amount: 22000,
        ),
      ),
      startsWith('Commute is ₱220.00 over budget. Fewer onsite days'),
    );
    expect(
      IssueMessages.of(
        const BudgetIssue(
          IssueType.overBudget,
          category: BudgetCategory.wants,
          amount: 32000,
        ),
      ),
      startsWith('Wants is ₱320.00 over budget.'),
    );
    expect(
      IssueMessages.of(
        const BudgetIssue(
          IssueType.nearLimit,
          category: BudgetCategory.familySupport,
        ),
      ),
      startsWith('Family Support has used over 90% of its budget.'),
    );
  });
}
