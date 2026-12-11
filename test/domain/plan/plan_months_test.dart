import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

MonthRef m(int year, int month) => MonthRef(year, month);

Plan planFrom(DateTime start, [DateTime? end]) => Plan(
  id: 'p',
  name: 'Test',
  startDate: start,
  endDate: end,
  incomeMode: IncomeMode.fixedMonthly,
  defaultMonthlyIncome: 1500000,
  createdAt: 0,
  updatedAt: 0,
);

void main() {
  group('MonthRef', () {
    test('steps, compares, counts and parses', () {
      expect(m(2026, 12) + 1, m(2027, 1));
      expect(m(2027, 1) + -2, m(2026, 11));
      expect(m(2027, 5).monthsAfter(m(2026, 11)), 6);
      expect(m(2026, 11) < m(2027, 1), isTrue);
      expect(MonthRef.later(m(2026, 11), m(2026, 10)), m(2026, 11));
      expect(m(2027, 2).key, '2027-02');
      expect(MonthRef.tryParse('2027-02'), m(2027, 2));
      expect(MonthRef.tryParse('2027-13'), isNull);
      expect(MonthRef.tryParse('27-2'), isNull);
      expect(m(2028, 2).dayCount, 29);
    });
  });

  group('with an end date', () {
    final plan = planFrom(DateTime(2026, 11, 3), DateTime(2027, 5, 3));

    test('Nov 3, 2026 to May 3, 2027 gives 7 months, future ones included', () {
      final months = planMonths(plan, DateTime(2026, 11, 20));
      expect(months, hasLength(7));
      expect(months.first, m(2026, 11));
      expect(months.last, m(2027, 5));
    });

    test('first and last months are partial', () {
      final first = planMonthSpan(plan, m(2026, 11));
      expect(first.start, DateTime.utc(2026, 11, 3));
      expect(first.end, DateTime.utc(2026, 11, 30));
      final last = planMonthSpan(plan, m(2027, 5));
      expect(last.start, DateTime.utc(2027, 5, 1));
      expect(last.end, DateTime.utc(2027, 5, 3));
    });

    test('a month outside the plan gets its full calendar month', () {
      final outside = planMonthSpan(plan, m(2027, 8));
      expect(outside.start, DateTime.utc(2027, 8, 1));
      expect(outside.end, DateTime.utc(2027, 8, 31));
      expect(isMonthInPlan(plan, m(2027, 8)), isFalse);
      expect(isMonthInPlan(plan, m(2027, 5)), isTrue);
    });

    test('no months when the end is before the start', () {
      final broken = planFrom(DateTime(2026, 11, 3), DateTime(2026, 10, 1));
      expect(planMonths(broken, DateTime(2026, 11, 3)), isEmpty);
    });
  });

  group('without an end date', () {
    final plan = planFrom(DateTime(2026, 11, 3));

    test('months run from the start month to the current month', () {
      expect(planMonths(plan, DateTime(2027, 2, 10)), [
        m(2026, 11),
        m(2026, 12),
        m(2027, 1),
        m(2027, 2),
      ]);
    });

    test('a plan starting in the future has just its start month', () {
      expect(planMonths(plan, DateTime(2026, 9, 1)), [m(2026, 11)]);
    });

    test('every month after the start is inside the plan', () {
      expect(isMonthInPlan(plan, m(2030, 1)), isTrue);
      expect(isMonthInPlan(plan, m(2026, 10)), isFalse);
    });
  });

  group('reconcile and backfill', () {
    final fixture = PlanFixture(completeDraft(PlanPreset.employee));
    final plan = fixture.plan; // starts Nov 3, 2026, no end date

    test('creates the months skipped while the app was closed', () {
      final existing = [fixture.month(m(2026, 11))];
      final created = backfillPlanMonths(
        plan: plan,
        existing: existing,
        categories: fixture.categories,
        today: DateTime(2027, 2, 1),
        ids: fixture.ids,
        clock: fixture.clock,
      );
      expect(created.map((c) => c.ref), [m(2026, 12), m(2027, 1), m(2027, 2)]);
    });

    test('keeps months outside the plan and flags them', () {
      final moved = plan.copyWith(startDate: DateTime(2027, 1, 1));
      final r = reconcilePlanMonths(
        plan: moved,
        existing: [m(2026, 11), m(2026, 12), m(2027, 1)],
        today: DateTime(2027, 2, 1),
      );
      expect(r.outsidePlan, [m(2026, 11), m(2026, 12)]);
      expect(r.toCreate, [m(2027, 2)]);
    });

    test('a new month starts from the defaults', () {
      final month = newPlanMonth(
        plan: plan,
        month: m(2026, 11),
        categories: fixture.categories,
        ids: fixture.ids,
        clock: fixture.clock,
      );
      expect(month.incomeMode, IncomeMode.fixedMonthly);
      expect(month.monthlyIncome, plan.defaultMonthlyIncome);
      // Weekdays from Nov 3 to Nov 30, 2026.
      expect(month.workdays, 20);
      expect(month.createdAt, fixture.clock.nowMillis);
      final rent = month.inputFor(fixture['Rent & Bills'].id)!;
      expect(rent.amount, 600000);
      expect(month.inputFor(fixture['Commute'].id)!.days, 0);
      expect(month.inputFor(fixture['Food'].id)!.pct, 3000);
      expect(month.inputs.map((i) => i.monthId).toSet(), {month.id});
    });

    test('fixed income is the full amount even in a partial month', () {
      final draft = completeDraft(
        PlanPreset.custom,
        today: DateTime(2026, 11, 25),
      );
      final p = PlanFixture(
        PlanDraft(
          name: draft.name,
          startDate: draft.startDate,
          incomeMode: IncomeMode.fixedMonthly,
          defaultMonthlyIncome: 1500000,
          categories: draft.categories,
        ),
      );
      final partial = newPlanMonth(
        plan: p.plan,
        month: m(2026, 11),
        categories: p.categories,
        ids: p.ids,
        clock: p.clock,
      );
      expect(p.calc(partial).income, 1500000);
    });

    test('a new month leaves out archived and deleted categories', () {
      final food = fixture['Food'].copyWith(archivedFrom: () => m(2027, 1));
      final wants = fixture['Wants'].copyWith(deletedAt: () => 1);
      final categories = [
        for (final c in fixture.categories)
          c.id == food.id ? food : (c.id == wants.id ? wants : c),
      ];
      MonthCategoryInput? inputIn(MonthRef ref, String id) => newPlanMonth(
        plan: plan,
        month: ref,
        categories: categories,
        ids: fixture.ids,
        clock: fixture.clock,
      ).inputFor(id);
      expect(inputIn(m(2026, 12), food.id), isNotNull);
      expect(inputIn(m(2027, 1), food.id), isNull);
      expect(inputIn(m(2026, 12), wants.id), isNull);
    });
  });
}
