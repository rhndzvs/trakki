import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/dashboard_aggregator.dart';
import 'package:trakki/domain/calculators/dashboard_range.dart';
import 'package:trakki/domain/calculators/period_categories.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/calculators/period_summary_calculator.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/period_budget.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

/// Start day 3; today is Nov 20, 2026, so today's period is 2026-11.
const startDay = 3;
final DateTime today = day(2026, 11, 20);
const currentKey = '2026-11';

final commute = category(
  'Commute',
  kind: CategoryKind.rateQuantity,
  unitRate: const Money(22000),
);
final savings = category('Savings', kind: CategoryKind.savings, sortOrder: 1);
final wants = category('Wants', sortOrder: 2);
final family = category('Family', sortOrder: 3);
final intern = [commute, savings, wants, family];
final job = perDaySource('Internship', 70000);

/// The PRD 6.5 plan for [key]: commute fixed ₱1,760 with 8 onsite days at
/// ₱220, savings 30%, wants 20%, family 30%.
List<Allocation> internPlan(String key) => [
  fixed(
    'Commute',
    176000,
    periodKey: key,
    units: 8,
    unitRate: const Money(22000),
  ),
  percent('Savings', 3000, periodKey: key),
  percent('Wants', 2000, periodKey: key),
  percent('Family', 3000, periodKey: key),
];

BudgetPeriod p(String key) => BudgetPeriod.fromKey(key, startDay);

List<PeriodResult> build(
  List<String> keys, {
  List<Category>? categories,
  List<Allocation> allocations = const [],
  List<PeriodIncome> incomes = const [],
  List<PeriodBudget> budgets = const [],
  List<Transaction> transactions = const [],
}) => PeriodSummaryBatch.build(
  periods: [for (final k in keys) p(k)],
  today: today,
  categories: categories ?? intern,
  sources: [job],
  allocations: allocations,
  periodIncomes: incomes,
  periodBudgets: budgets,
  transactions: transactions,
);

DashboardSummary summarize(
  List<PeriodResult> results, [
  DashboardRange range = const ThisPeriodRange(),
]) => DashboardAggregator.summarize(
  results: results,
  range: range,
  currentKey: currentKey,
);

Money actualOf(DashboardSummary s, String id) =>
    s.categoryTotals.singleWhere((t) => t.category.id == id).actual;

Money budgetOf(DashboardSummary s, String id) =>
    s.categoryTotals.singleWhere((t) => t.category.id == id).budget;

/// 20 workdays at ₱700 in [key].
PeriodIncome workdays(String key, {int units = 20}) =>
    incomeRow('Internship', amountMinor: 70000, units: units, periodKey: key);

void main() {
  group('PRD 6.5 reference case, one period', () {
    final allocations = internPlan(currentKey);
    final incomes = [workdays(currentKey)];
    final deposit = expense('Savings', 420000, day(2026, 11, 10));
    final lunch = expense('Wants', 50000, day(2026, 11, 12));

    test('matches the period summary exactly', () {
      final results = build(
        [currentKey],
        allocations: allocations,
        incomes: incomes,
        transactions: [deposit, lunch],
      );
      final s = summarize(results);
      final direct = PeriodSummaryCalculator.calculate(
        period: p(currentKey),
        today: today,
        categories: PeriodCategories.forPeriod(
          all: intern,
          periodKey: currentKey,
          allocations: allocations,
          transactions: [deposit, lunch],
        ),
        allocations: allocations,
        sources: [job],
        periodIncomes: incomes,
        periodBudget: null,
        transactions: [deposit, lunch],
      );

      expect(s.totalIncome, const Money(1400000));
      expect(s.totalIncome, direct.totalIncome);
      expect(s.periods.map((x) => x.key), [currentKey]);
      for (final line in direct.lines) {
        expect(actualOf(s, line.category.id), line.actual);
        expect(budgetOf(s, line.category.id), line.target ?? line.allocated);
      }
      expect(budgetOf(s, 'Commute'), const Money(176000));
      expect(actualOf(s, 'Commute'), const Money(176000)); // 8 × ₱220
      expect(budgetOf(s, 'Savings'), const Money(524000)); // with leftover
      expect(budgetOf(s, 'Wants'), const Money(280000));
      expect(budgetOf(s, 'Family'), const Money(420000));
      // Savings is never spent; commute counts through rate × units.
      expect(s.totalSaved, const Money(420000));
      expect(s.totalSpent, const Money(176000 + 50000));
      expect(s.incomeSeries, [const Money(1400000)]);
      expect(s.savedCumulative, [const Money(420000)]);
      expect(s.targetCumulative, [const Money(524000)]);
      expect(s.spendingSeries.map((x) => x.category.id), [
        'Commute',
        'Wants',
        'Family',
      ]);
    });
  });

  group('periods in range', () {
    test('no active period: no data, no periods', () {
      final s = summarize(
        build(['2026-09', '2026-10', currentKey]),
        const AllTimeRange(),
      );
      expect(s.hasAnyData, isFalse);
      expect(s.firstActiveKey, isNull);
      expect(s.periods, isEmpty);
      expect(s.totalIncome, Money.zero);
    });

    test('the start is clamped to the first active period', () {
      final results = build(
        ['2026-07', '2026-08', '2026-09', '2026-10', currentKey],
        // July and August only have a plan (browsed, never used).
        allocations: [...internPlan('2026-07'), ...internPlan('2026-08')],
        incomes: [workdays('2026-10'), workdays(currentKey)],
      );
      final six = summarize(results, const LastPeriodsRange(6));
      expect(six.firstActiveKey, '2026-10');
      expect(six.periods.map((x) => x.key), ['2026-10', currentKey]);
      final all = summarize(results, const AllTimeRange());
      expect(all.periods.map((x) => x.key), ['2026-10', currentKey]);
    });

    test('an inactive period inside the range is zeros, not skipped', () {
      final results = build(
        ['2026-09', '2026-10', currentKey],
        allocations: [
          ...internPlan('2026-09'),
          ...internPlan('2026-10'),
          ...internPlan(currentKey),
        ],
        incomes: [workdays('2026-09'), workdays(currentKey)],
        transactions: [
          expense('Savings', 10000, day(2026, 9, 10)),
          expense('Savings', 20000, day(2026, 11, 10)),
        ],
      );
      final s = summarize(results, const LastPeriodsRange(3));
      expect(s.periods.map((x) => x.key), ['2026-09', '2026-10', currentKey]);
      expect(s.incomeSeries, [
        const Money(1400000),
        Money.zero,
        const Money(1400000),
      ]);
      expect(s.savedCumulative, [
        const Money(10000),
        const Money(10000),
        const Money(30000),
      ]);
      expect(s.targetCumulative, [
        const Money(524000),
        const Money(524000),
        const Money(1048000),
      ]);
      // October's plan (with no income) is left out of the totals.
      expect(budgetOf(s, 'Commute'), const Money(352000));
      expect(s.totalIncome, const Money(2800000));
    });

    test('a period after today is never in range', () {
      final results = build(
        ['2026-10', currentKey, '2026-12'],
        incomes: [
          workdays('2026-10'),
          workdays(currentKey),
          workdays('2026-12'),
        ],
      );
      final custom = summarize(
        results,
        const CustomRange(fromKey: '2026-10', toKey: '2026-12'),
      );
      expect(custom.periods.map((x) => x.key), ['2026-10', currentKey]);
      expect(custom.totalIncome, const Money(2800000));
      final all = summarize(results, const AllTimeRange());
      expect(all.periods.last.key, currentKey);
    });

    test('a range that ends before the first active period is empty', () {
      final results = build(
        ['2026-08', '2026-09', '2026-10', currentKey],
        incomes: [workdays('2026-10')],
      );
      final s = summarize(
        results,
        const CustomRange(fromKey: '2026-08', toKey: '2026-09'),
      );
      expect(s.hasAnyData, isTrue);
      expect(s.periods, isEmpty);
    });

    test('a transaction alone makes a period active', () {
      final s = summarize(
        build(
          ['2026-10', currentKey],
          transactions: [expense('Wants', 5000, day(2026, 10, 5))],
        ),
        const AllTimeRange(),
      );
      expect(s.firstActiveKey, '2026-10');
      expect(s.totalSpent, const Money(5000));
    });
  });

  group('categories', () {
    final old = category('Old', archived: true, sortOrder: -1);
    final gone = category('Gone', archived: true, sortOrder: 9);

    test('an archived category shows only with data in range, last', () {
      final s = summarize(
        build(
          ['2026-10', currentKey],
          categories: [...intern, old, gone],
          incomes: [workdays('2026-10'), workdays(currentKey)],
          transactions: [expense('Old', 7000, day(2026, 10, 8))],
        ),
        const LastPeriodsRange(3),
      );
      expect(s.categoryTotals.map((t) => t.category.id), [
        'Commute',
        'Savings',
        'Wants',
        'Family',
        'Old',
      ]);
      expect(actualOf(s, 'Old'), const Money(7000));
      expect(s.totalSpent, const Money(7000));

      // Its data is in October only, so This period leaves it out.
      final now = summarize(
        build(
          ['2026-10', currentKey],
          categories: [...intern, old, gone],
          incomes: [workdays('2026-10'), workdays(currentKey)],
          transactions: [expense('Old', 7000, day(2026, 10, 8))],
        ),
      );
      expect(
        now.categoryTotals.map((t) => t.category.id),
        isNot(contains('Old')),
      );
    });

    test('no savings category: hasSavingsCategory is false', () {
      final s = summarize(
        build(
          [currentKey],
          categories: [wants],
          incomes: [workdays(currentKey)],
        ),
      );
      expect(s.hasSavingsCategory, isFalse);
      expect(s.savedCumulative, [Money.zero]);
    });
  });

  group('shares of all the category totals', () {
    Map<String, int> shares(DashboardSummary s) => {
      for (final t in s.categoryTotals) t.category.id: t.shareBasisPoints,
    };

    test('savings and commute count, in one period', () {
      final s = summarize(
        build(
          [currentKey],
          allocations: internPlan(currentKey), // commute costs ₱1,760
          incomes: [workdays(currentKey)],
          transactions: [
            expense('Savings', 88000, day(2026, 11, 10)),
            expense('Wants', 88000, day(2026, 11, 12)),
          ],
        ),
      );
      expect(shares(s), {
        'Commute': 5000,
        'Savings': 2500,
        'Wants': 2500,
        'Family': 0,
      });
    });

    test('add up over the range, archived categories included', () {
      final s = summarize(
        build(
          ['2026-10', currentKey],
          categories: [wants, category('Old', archived: true)],
          transactions: [
            expense('Wants', 10000, day(2026, 10, 8)),
            expense('Wants', 20000, day(2026, 11, 8)),
            expense('Old', 10000, day(2026, 10, 9)),
          ],
        ),
        const AllTimeRange(),
      );
      expect(shares(s), {'Wants': 7500, 'Old': 2500});
    });

    test('nothing spent or saved: all zero', () {
      final s = summarize(build([currentKey], incomes: [workdays(currentKey)]));
      expect(shares(s).values, everyElement(0));
    });

    test('round down, so they never pass 100% together', () {
      final s = summarize(
        build(
          [currentKey],
          categories: [savings, wants, family],
          transactions: [
            for (final id in ['Savings', 'Wants', 'Family'])
              expense(id, 100, day(2026, 11, 8)),
          ],
        ),
      );
      expect(shares(s).values, everyElement(3333));
    });

    test('a single category has all of it', () {
      final s = summarize(
        build(
          [currentKey],
          categories: [wants],
          transactions: [expense('Wants', 1, day(2026, 11, 8))],
        ),
      );
      expect(shares(s), {'Wants': 10000});
    });
  });
}
