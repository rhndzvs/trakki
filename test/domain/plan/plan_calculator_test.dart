import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

const nov = MonthRef(2026, 11);

void main() {
  group('worked example 1 (Intern preset)', () {
    final p = PlanFixture(
      presetDraft(PlanPreset.intern, DateTime(2026, 11, 3)),
    );
    MonthResult intern({int onsite = 8, Map<String, int> pct = const {}}) =>
        p.calc(
          p.month(
            nov,
            income: 50000,
            workdays: 20,
            values: {'Commute': onsite, ...pct},
          ),
        );

    test('₱500 × 20 days: income, commute and distributable', () {
      final r = intern();
      expect(r.income, 1000000);
      expect(r[p['Commute'].id]!.budget, 176000);
      expect(r.distributable, 824000);
    });

    test('percentage budgets, unallocated and savings', () {
      final r = intern();
      expect(r.savingsBase, 247200);
      expect(r[p['Wants'].id]!.budget, 164800);
      expect(r[p['Family Support'].id]!.budget, 247200);
      expect(r.unallocated, 164800);
      expect(r[p['Savings'].id]!.budget, 412000);
      expect(r.issues, isEmpty);
    });

    test('9 onsite days cost ₱1,980 and fire the cap warning', () {
      final r = intern(onsite: 9);
      expect(r[p['Commute'].id]!.actual, 198000);
      expect(r.issues, [
        PlanIssue(
          PlanIssueType.capExceeded,
          categoryId: p['Commute'].id,
          amount: 22000,
        ),
      ]);
    });

    test('50/30/30 fires the over-allocation error', () {
      final r = intern(
        pct: {'Savings': 5000, 'Wants': 3000, 'Family Support': 3000},
      );
      expect(
        r.issues.first,
        const PlanIssue(PlanIssueType.overAllocated, amount: 11000),
      );
      expect(r.hasErrors, isTrue);
    });

    test('₱50 × 10 days gives a ₱500 commute budget', () {
      final m = p.month(nov, income: 5000, workdays: 10);
      expect(p.calc(m)[p['Commute'].id]!.budget, 50000);
    });
  });

  group('worked examples 2 to 4 (Employee preset, completed)', () {
    final p = PlanFixture(completeDraft(PlanPreset.employee));
    MonthResult employee(int? income, {int days = 0, bool unset = false}) =>
        p.calc(
          p.month(
            nov,
            income: income,
            clearIncome: unset,
            values: {'Commute': days},
          ),
        );
    int budget(MonthResult r, String name) => r[p[name].id]!.budget;

    test('2: ₱20,000 with rent, commute and four percentages', () {
      final r = employee(2000000, days: 18);
      expect(r.fixedTotal, 600000);
      expect(budget(r, 'Rent & Bills'), 600000);
      expect(budget(r, 'Commute'), 200000);
      expect(r.distributable, 1200000);
      expect(budget(r, 'Food'), 360000);
      expect(budget(r, 'Family'), 180000);
      expect(budget(r, 'Wants'), 180000);
      expect(r.savingsBase, 240000);
      expect(r.unallocated, 240000);
      expect(budget(r, 'Savings'), 480000);
      expect(r.categories.fold(0, (s, c) => s + c.budget), 2000000);
      expect(r.leftToSpend, 720000);
      expect(r[p['Commute'].id]!.actual, 180000);
      expect(r.issues, isEmpty);
    });

    test('2: 21 commute days cost ₱2,100 and fire the cap warning', () {
      final r = employee(2000000, days: 21);
      expect(r.issues, [
        PlanIssue(
          PlanIssueType.capExceeded,
          categoryId: p['Commute'].id,
          amount: 10000,
        ),
      ]);
    });

    test('3: ₱7,000 clamps the commute cap to ₱1,000, no error', () {
      final r = employee(700000);
      expect(budget(r, 'Commute'), 100000);
      expect(r.distributable, 0);
      for (final name in ['Food', 'Family', 'Wants', 'Savings']) {
        expect(budget(r, name), 0, reason: name);
      }
      expect(r.issues, isEmpty);
    });

    test('4: ₱5,000 fires the fixed-costs error', () {
      final r = employee(500000);
      expect(r.issues, [
        const PlanIssue(PlanIssueType.fixedCostsTooHigh, amount: 100000),
      ]);
      expect(budget(r, 'Commute'), 0);
      expect(r.distributable, 0);
      expect(planMonthHealth(r), PlanMonthHealth.needsFixing);
    });

    test('4: with income not set there is no error, only "Add income"', () {
      final r = employee(null, unset: true);
      expect(r.incomeSet, isFalse);
      expect(r.income, 0);
      expect(r.issues, isEmpty);
      expect(planMonthHealth(r), PlanMonthHealth.needsIncome);
    });

    test('a typed ₱0 income counts as set, so the error fires', () {
      final r = employee(0);
      expect(r.incomeSet, isTrue);
      expect(r.issues.single.type, PlanIssueType.fixedCostsTooHigh);
    });

    test('a month can change its own fixed amount', () {
      final m = p.month(nov, income: 2000000, values: {'Rent & Bills': 800000});
      expect(budget(p.calc(m), 'Rent & Bills'), 800000);
      expect(p.calc(m).distributable, 1000000);
    });
  });

  group('income modes', () {
    final p = PlanFixture(completeDraft(PlanPreset.custom));

    test('fixed monthly uses the amount as is', () {
      expect(p.calc(p.month(nov, income: 1500000)).income, 1500000);
    });

    test(
      'daily rate multiplies by workdays; 0 workdays gives ₱0, still set',
      () {
        final daily = p.month(
          nov,
          mode: IncomeMode.dailyRate,
          income: 60000,
          workdays: 15,
        );
        expect(p.calc(daily).income, 900000);
        final none = p.month(
          nov,
          mode: IncomeMode.dailyRate,
          income: 60000,
          workdays: 0,
        );
        expect(p.calc(none).income, 0);
        expect(p.calc(none).incomeSet, isTrue);
      },
    );
  });

  group('rounding', () {
    final p = PlanFixture(completeDraft(PlanPreset.custom));

    test('splits round down; the leftover centavo goes to savings', () {
      final r = p.calc(p.month(nov, income: 10001)); // ₱100.01, 20/80
      expect(r.savingsBase, 2000);
      expect(r[p['Spending'].id]!.budget, 8000);
      expect(r.unallocated, 1);
      expect(r[p['Savings'].id]!.budget, 2001);
    });

    test('two-decimal percentages are exact', () {
      final r = p.calc(
        p.month(
          nov,
          income: 100000,
          values: {'Savings': 1250, 'Spending': 3333},
        ),
      );
      expect(r.savingsBase, 12500);
      expect(r[p['Spending'].id]!.budget, 33330);
      expect(r.unallocated, 100000 - 12500 - 33330);
    });
  });

  group('per-day categories', () {
    final p = PlanFixture(
      PlanDraft(
        name: 'Two caps',
        startDate: DateTime(2026, 11),
        incomeMode: IncomeMode.fixedMonthly,
        categories: const [
          CategoryDraft(
            name: 'A',
            kind: CategoryKind.perDay,
            colorKey: 'sky',
            iconKey: 'bus',
            ratePerDay: 1000,
            monthlyCap: 3000,
          ),
          CategoryDraft(
            name: 'B',
            kind: CategoryKind.perDay,
            colorKey: 'teal',
            iconKey: 'bus',
            ratePerDay: 1000,
            monthlyCap: 5000,
          ),
          CategoryDraft(
            name: 'Savings',
            kind: CategoryKind.savings,
            colorKey: 'emerald',
            iconKey: 'savings',
            defaultPct: 5000,
          ),
        ],
      ),
    );

    test('caps clamp in category order to what is left', () {
      final r = p.calc(p.month(nov, income: 6000));
      expect(r[p['A'].id]!.budget, 3000);
      expect(r[p['B'].id]!.budget, 3000);
      expect(r.distributable, 0);
      expect(r.issues, isEmpty);
    });

    test('actual is days × rate and never counts toward left to spend', () {
      final r = p.calc(p.month(nov, income: 100000, values: {'A': 2}));
      expect(r[p['A'].id]!.actual, 2000);
      expect(r.leftToSpend, 0);
    });

    test('a cap of ₱0 warns for any day', () {
      final zero = PlanFixture(
        PlanDraft(
          name: 'Zero cap',
          startDate: DateTime(2026, 11),
          incomeMode: IncomeMode.fixedMonthly,
          categories: const [
            CategoryDraft(
              name: 'Ride',
              kind: CategoryKind.perDay,
              colorKey: 'sky',
              iconKey: 'bus',
              ratePerDay: 500,
              monthlyCap: 0,
            ),
            CategoryDraft(
              name: 'Savings',
              kind: CategoryKind.savings,
              colorKey: 'emerald',
              iconKey: 'savings',
              defaultPct: 0,
            ),
          ],
        ),
      );
      final r = zero.calc(zero.month(nov, income: 100000, values: {'Ride': 1}));
      expect(r.issues.single.type, PlanIssueType.capExceeded);
    });
  });

  group('statuses and warnings', () {
    final p = PlanFixture(completeDraft(PlanPreset.employee));
    final m = p.month(nov, income: 2000000);
    CategoryResult result(String name, int spent) =>
        p.calc(m, [p.entry(m, name, spent)])[p[name].id]!;

    test('percentage: above 90% is near limit, exactly 90% is on track', () {
      expect(result('Wants', 162001).status, BudgetStatus.nearLimit);
      expect(result('Wants', 162000).status, BudgetStatus.onTrack);
      expect(result('Wants', 180001).status, BudgetStatus.overBudget);
    });

    test('fixed: paying exactly is on track, never near limit', () {
      expect(result('Rent & Bills', 600000).status, BudgetStatus.onTrack);
      final over = p.calc(m, [p.entry(m, 'Rent & Bills', 600001)]);
      expect(
        over.issues.single,
        PlanIssue(
          PlanIssueType.overBudget,
          categoryId: p['Rent & Bills'].id,
          amount: 1,
        ),
      );
    });

    test(
      'savings is a goal: reaching it is good, falling short is neutral',
      () {
        expect(result('Savings', 480000).status, BudgetStatus.goalReached);
        expect(result('Savings', 1).status, BudgetStatus.belowGoal);
        expect(p.calc(m, [p.entry(m, 'Savings', 900000)]).issues, isEmpty);
      },
    );

    test('issues: errors first, then warnings in category order', () {
      final over = p.month(nov, income: 2000000, values: {'Food': 9000});
      final r = p.calc(over, [
        p.entry(over, 'Wants', 999999),
        p.entry(over, 'Family', 1),
      ]);
      expect(r.issues.map((i) => i.type), [
        PlanIssueType.overAllocated,
        PlanIssueType.overBudget,
      ]);
    });

    test('left to spend sums the percentage categories only', () {
      final r = p.calc(m, [
        p.entry(m, 'Food', 60000),
        p.entry(m, 'Rent & Bills', 600000),
        p.entry(m, 'Savings', 1000),
      ]);
      expect(r.leftToSpend, 720000 - 60000);
    });
  });

  group('which categories take part', () {
    final p = PlanFixture(completeDraft(PlanPreset.employee));

    test('a category without a live input in the month is left out', () {
      final m = p.month(nov, income: 2000000);
      final food = p['Food'].id;
      final without = m.copyWith(
        inputs: [
          for (final i in m.inputs)
            i.categoryId == food ? i.copyWith(deletedAt: () => 1) : i,
        ],
      );
      final r = p.calc(without, [p.entry(without, 'Food', 5000)]);
      expect(r[food], isNull);
      expect(r.categories, hasLength(5));
      // Its percentage no longer counts, so more is left over for savings.
      expect(r.percentTotal, 5000);
    });

    test('entries of other categories and deleted entries are ignored', () {
      final m = p.month(nov, income: 2000000);
      final deleted = p.entry(m, 'Wants', 5000).copyWith(deletedAt: () => 1);
      expect(p.calc(m, [deleted])[p['Wants'].id]!.actual, 0);
    });
  });
}
