import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  final base = presetDraft(PlanPreset.custom, DateTime(2026, 11, 3));
  PlanDraft withPlan({String? name, DateTime? end, int? income}) => PlanDraft(
    name: name ?? base.name,
    startDate: base.startDate,
    endDate: end,
    incomeMode: base.incomeMode,
    defaultMonthlyIncome: income,
    categories: base.categories,
  );

  test('plan problems: name, dates and negative income', () {
    expect(withPlan(name: ' ').planProblems, [PlanProblem.nameEmpty]);
    expect(withPlan(name: 'x' * 41).planProblems, [PlanProblem.nameTooLong]);
    expect(withPlan(end: DateTime(2026, 11, 2)).planProblems, [
      PlanProblem.endBeforeStart,
    ]);
    expect(withPlan(end: DateTime(2026, 11, 3)).planProblems, isEmpty);
    expect(withPlan(income: -1).planProblems, [PlanProblem.negativeIncome]);
  });

  test('income may stay empty ("Skip for now")', () {
    expect(withPlan().isValid, isTrue);
  });

  test('build gives ids, timestamps, trimmed names and positions', () {
    final clock = FixedClock(DateTime.utc(2026, 11, 3, 8));
    final draft = PlanDraft(
      name: '  Mine ',
      startDate: DateTime(2026, 11, 3),
      incomeMode: IncomeMode.fixedMonthly,
      defaultMonthlyIncome: 1000000,
      categories: [
        base.categories[0].copyWith(name: ' Savings '),
        base.categories[1],
      ],
    );
    final built = draft.build(ids: SequentialIds(), clock: clock);
    expect(built.plan.id, 'id-1');
    expect(built.plan.name, 'Mine');
    expect(built.plan.createdAt, clock.nowMillis);
    expect(built.plan.updatedAt, clock.nowMillis);
    expect(built.plan.deletedAt, isNull);
    expect(built.categories.map((c) => (c.id, c.name, c.position, c.planId)), [
      ('id-2', 'Savings', 0, 'id-1'),
      ('id-3', 'Spending', 1, 'id-1'),
    ]);
  });

  test('build refuses an invalid draft', () {
    final invalid = presetDraft(PlanPreset.student, DateTime(2026, 11, 3));
    expect(
      () => invalid.build(
        ids: SequentialIds(),
        clock: FixedClock(DateTime(2026)),
      ),
      throwsStateError,
    );
  });
}
