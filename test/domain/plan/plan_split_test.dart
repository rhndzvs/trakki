import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  final p = PlanFixture(completeDraft(PlanPreset.employee));
  const nov = MonthRef(2026, 11);
  PlanSplit split(PlanMonth m) => planSplitOf(p.calc(m));

  test('budgets make up the income exactly, shares add up to 100%', () {
    final s = split(p.month(nov, income: 2000000));
    expect(s.canDraw, isTrue);
    expect(s.slices.map((x) => x.categoryId), p.categories.map((c) => c.id));
    expect(s.slices.fold(0, (t, x) => t + x.amount), 2000000);
    expect(s.slices.fold(0, (t, x) => t + x.shareBasisPoints), fullPercent);
  });

  test('uneven shares still add up to exactly 100%', () {
    final s = split(
      p.month(nov, income: 2000003, values: {'Food': 3333, 'Family': 3333}),
    );
    expect(s.slices.fold(0, (t, x) => t + x.shareBasisPoints), fullPercent);
  });

  test('₱0 categories stay in the list', () {
    final s = split(p.month(nov, income: 700000));
    expect(s.slices, hasLength(6));
    expect(s.slices.where((x) => x.amount == 0), hasLength(4));
  });

  test(
    'cannot be drawn without income, over 100%, or with fixed costs too high',
    () {
      expect(
        split(p.month(nov, income: 0, values: {'Rent & Bills': 0})).isEmpty,
        isTrue,
      );
      final over = split(p.month(nov, income: 2000000, values: {'Food': 9000}));
      expect(over.canDraw, isFalse);
      expect(over.blockingIssue!.type, PlanIssueType.overAllocated);
      final fixed = split(p.month(nov, income: 500000));
      expect(fixed.blockingIssue!.type, PlanIssueType.fixedCostsTooHigh);
    },
  );

  group('month health', () {
    PlanMonthHealth health(PlanMonth m, [List<PlanEntry> e = const []]) =>
        planMonthHealth(p.calc(m, e));
    final ok = p.month(nov, income: 2000000);

    test('in order of urgency', () {
      expect(
        health(p.month(nov, income: 2000000, values: {'Food': 9000})),
        PlanMonthHealth.needsFixing,
      );
      expect(
        health(p.month(nov, clearIncome: true)),
        PlanMonthHealth.needsIncome,
      );
      expect(
        health(ok, [p.entry(ok, 'Food', 400000)]),
        PlanMonthHealth.overBudget,
      );
      expect(
        health(p.month(nov, income: 2000000, values: {'Commute': 25})),
        PlanMonthHealth.overBudget,
      );
      expect(
        health(ok, [p.entry(ok, 'Food', 340000)]),
        PlanMonthHealth.nearLimit,
      );
      expect(health(ok), PlanMonthHealth.onTrack);
    });

    test('over 100% wins over a missing income', () {
      final both = p.month(nov, clearIncome: true, values: {'Food': 9000});
      expect(health(both), PlanMonthHealth.needsFixing);
    });
  });
}
