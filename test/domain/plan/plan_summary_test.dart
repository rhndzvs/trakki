import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  group('dashboard range', () {
    final p = PlanFixture(
      completeDraft(PlanPreset.custom),
    ); // starts Nov 3, 2026

    test('the whole plan when it has an end date', () {
      final ended = p.plan.copyWith(endDate: () => DateTime(2027, 5, 3));
      final range = dashboardRange(ended, DateTime(2027, 9, 1));
      expect(range.isWholePlan, isTrue);
      // Months kept outside the dates still count.
      expect(range.contains(const MonthRef(2025, 1)), isTrue);
    });

    test('otherwise the last 6 months up to the current month', () {
      final range = dashboardRange(p.plan, DateTime(2027, 6, 15));
      expect(
        range,
        const DashboardRange.months(
          from: MonthRef(2027, 1),
          to: MonthRef(2027, 6),
        ),
      );
      expect(range.contains(const MonthRef(2026, 12)), isFalse);
    });

    test('up to the start month while the plan has not started', () {
      final range = dashboardRange(p.plan, DateTime(2026, 8, 1));
      expect(range.to, const MonthRef(2026, 11));
      expect(range.contains(const MonthRef(2026, 11)), isTrue);
    });
  });

  group('summary', () {
    final p = PlanFixture(completeDraft(PlanPreset.employee));
    PlanMonthView view(PlanMonth m, [List<PlanEntry> e = const []]) =>
        buildPlanMonthView(
          plan: p.plan,
          categories: p.categories,
          month: m,
          entries: e,
        );

    final nov = p.month(
      const MonthRef(2026, 11),
      income: 2000000,
      values: {'Commute': 10},
    );
    final dec = p.month(const MonthRef(2026, 12), income: 2000000);
    final views = [
      view(dec, [p.entry(dec, 'Savings', 300000), p.entry(dec, 'Food', 50000)]),
      view(nov, [
        p.entry(nov, 'Savings', 500000),
        p.entry(nov, 'Wants', 20000),
      ]),
    ];
    final s = summarizePlan(
      range: const DashboardRange.wholePlan(),
      views: views,
    );

    test('totals: income, saved, spent and savings rate', () {
      expect(s.totalIncome, 4000000);
      expect(s.saved, 800000);
      // Commute 10 × ₱100 + Wants ₱200 + Food ₱500.
      expect(s.spent, 100000 + 20000 + 50000);
      expect(s.savingsRate, 800000 * fullPercent ~/ 4000000);
    });

    test('months oldest first with running savings', () {
      expect(s.months.map((x) => x.month), [nov.ref, dec.ref]);
      expect(s.months.map((x) => x.cumulativeSaved), [500000, 800000]);
      expect(s.months.map((x) => x.cumulativeSavingsGoal), [480000, 960000]);
      expect(
        s.months.first.spentByCategory.keys,
        isNot(contains(p['Savings'].id)),
      );
    });

    test('By category: budget, actual and status per category in order', () {
      expect(
        s.categories.map((c) => c.category.name),
        p.categories.map((c) => c.name),
      );
      final savings = s.categories.last;
      expect(savings.budget, 960000);
      expect(savings.actual, 800000);
      expect(savings.status, BudgetStatus.belowGoal);
      final rent = s.categories.first;
      expect(rent.status, BudgetStatus.onTrack);
    });

    test('a category archived during the range still has its row', () {
      final food = p['Food'].id;
      final jan = p.month(const MonthRef(2027, 1), income: 2000000);
      final janWithout = jan.copyWith(
        inputs: [
          for (final i in jan.inputs)
            if (i.categoryId != food) i,
        ],
      );
      final withArchive = summarizePlan(
        range: const DashboardRange.wholePlan(),
        views: [...views, view(janWithout)],
      );
      final foodRow = withArchive.categories.firstWhere(
        (c) => c.category.id == food,
      );
      expect(foodRow.budget, 360000 * 2);
    });

    test('only months in range count', () {
      final only = summarizePlan(
        range: const DashboardRange.months(
          from: MonthRef(2026, 12),
          to: MonthRef(2027, 5),
        ),
        views: views,
      );
      expect(only.months.map((x) => x.month), [dec.ref]);
      expect(only.totalIncome, 2000000);
    });

    test('no savings rate without income', () {
      final empty = summarizePlan(
        range: const DashboardRange.wholePlan(),
        views: const [],
      );
      expect(empty.savingsRate, isNull);
      expect(empty.hasIncome, isFalse);
    });
  });
}
