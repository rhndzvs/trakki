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

  test('headline and next step split the same text for the banner', () {
    const wants = BudgetIssue(
      IssueType.overBudget,
      category: BudgetCategory.wants,
      amount: 32000,
    );
    expect(IssueMessages.headline(wants), 'Wants is ₱320.00 over budget.');
    expect(
      IssueMessages.nextStep(wants),
      'Try to hold back on Wants for the rest of the month.',
    );
    expect(
      IssueMessages.of(wants),
      '${IssueMessages.headline(wants)} ${IssueMessages.nextStep(wants)}',
    );
  });

  test('over-allocation stays one message with no separate next step', () {
    const over = BudgetIssue(IssueType.overAllocated, amount: 11000);
    expect(IssueMessages.nextStep(over), isNull);
    expect(IssueMessages.of(over), IssueMessages.headline(over));
  });
}
