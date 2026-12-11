import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/messages/issue_messages.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  // Any month of the Intern plan: it names the issues' categories.
  final intern = PlanFixture(internDraft());
  final result = intern.calc(intern.month(const MonthRef(2026, 11)));
  String id(String name) => intern[name].id;

  test('each issue says what happened and what to do', () {
    expect(
      IssueMessages.of(
        const PlanIssue(PlanIssueType.overAllocated, amount: 11000),
        result,
      ),
      startsWith('Allocations total 110%.'),
    );
    expect(
      IssueMessages.of(
        PlanIssue(
          PlanIssueType.capExceeded,
          categoryId: id('Commute'),
          amount: 22000,
        ),
        result,
      ),
      startsWith('Commute is ₱220.00 over budget. Fewer onsite days'),
    );
    expect(
      IssueMessages.of(
        PlanIssue(
          PlanIssueType.overBudget,
          categoryId: id('Wants'),
          amount: 32000,
        ),
        result,
      ),
      startsWith('Wants is ₱320.00 over budget.'),
    );
    expect(
      IssueMessages.of(
        PlanIssue(PlanIssueType.nearLimit, categoryId: id('Family Support')),
        result,
      ),
      startsWith('Family Support has used over 90% of its budget.'),
    );
    expect(
      IssueMessages.of(
        const PlanIssue(PlanIssueType.fixedCostsTooHigh, amount: 100000),
        result,
      ),
      startsWith('Fixed costs are ₱1,000.00 more than your income.'),
    );
  });

  test('headline and next step split the same text for the banner', () {
    final wants = PlanIssue(
      PlanIssueType.overBudget,
      categoryId: id('Wants'),
      amount: 32000,
    );
    expect(
      IssueMessages.headline(wants, result),
      'Wants is ₱320.00 over budget.',
    );
    expect(
      IssueMessages.nextStep(wants, result),
      'Try to hold back on Wants for the rest of the month.',
    );
    expect(
      IssueMessages.of(wants, result),
      '${IssueMessages.headline(wants, result)} '
      '${IssueMessages.nextStep(wants, result)}',
    );
  });

  test('over-allocation stays one message with no separate next step', () {
    const over = PlanIssue(PlanIssueType.overAllocated, amount: 11000);
    expect(IssueMessages.nextStep(over, result), isNull);
    expect(
      IssueMessages.of(over, result),
      IssueMessages.headline(over, result),
    );
  });
}
