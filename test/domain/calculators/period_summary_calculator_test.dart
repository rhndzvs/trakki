import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/domain/calculators/period_summary.dart';
import 'package:trakki/domain/calculators/period_summary_calculator.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/period_budget.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

// The Intern starter (PRD 6.5), deliberately listed out of sort order.
final familySupport = category('family', sortOrder: 3);
final commute = category(
  'commute',
  kind: CategoryKind.rateQuantity,
  sortOrder: 0,
  unitRate: const Money(22000),
);
final wants = category('wants', sortOrder: 2);
final savings = category('savings', kind: CategoryKind.savings, sortOrder: 1);
final internCategories = [familySupport, commute, wants, savings];

List<Allocation> internAllocations({int? onsiteDays = 8}) => [
  fixed('commute', 176000, units: onsiteDays, unitRate: const Money(22000)),
  percent('savings', 3000),
  percent('wants', 2000),
  percent('family', 3000),
];

PeriodSummary summarize({
  List<Category>? categories,
  List<Allocation>? allocations,
  List<Transaction> transactions = const [],
  PeriodBudget? periodBudget,
  int workdayCount = 20,
  DateTime? today,
}) => PeriodSummaryCalculator.calculate(
  period: nov,
  today: today ?? day(2026, 11, 20),
  categories: categories ?? internCategories,
  allocations: allocations ?? internAllocations(),
  sources: [perDaySource('job', 70000)],
  periodIncomes: [incomeRow('job', amountMinor: 70000, units: workdayCount)],
  periodBudget: periodBudget ?? budget(),
  transactions: transactions,
);

CategoryLine lineFor(PeriodSummary s, String id) =>
    s.lines.singleWhere((l) => l.category.id == id);

void main() {
  group('PRD 6.5 reference (₱700 × 20 days, 8 onsite days)', () {
    final s = summarize();

    test('income, allocated, unallocated', () {
      expect(s.totalIncome, const Money(1400000));
      expect(s.totalAllocated, const Money(1296000));
      expect(s.unallocated, const Money(104000));
      expect(s.isOverAllocated, isFalse);
      expect(s.overAllocatedBy, Money.zero);
    });

    test('commute: allocated equals actual, so it is at limit', () {
      final line = lineFor(s, 'commute');
      expect(line.allocated, const Money(176000));
      expect(line.actual, const Money(176000));
      expect(line.remaining, Money.zero);
      expect(line.progressBasisPoints, 10000);
      expect(line.status, CategoryStatus.atLimit);
      expect(line.target, isNull);
    });

    test('savings: 420,000 base plus 104,000 unallocated = 524,000', () {
      final line = lineFor(s, 'savings');
      expect(line.allocated, const Money(420000));
      expect(line.target, const Money(524000));
      expect(line.actual, Money.zero);
      expect(line.remaining, const Money(524000));
      expect(line.progressBasisPoints, 0);
      expect(line.status, CategoryStatus.inProgress);
    });

    test('wants and family support', () {
      expect(lineFor(s, 'wants').allocated, const Money(280000));
      expect(lineFor(s, 'family').allocated, const Money(420000));
      expect(lineFor(s, 'wants').status, CategoryStatus.ok);
    });

    test('lines are in sortOrder, not input order', () {
      expect(s.lines.map((l) => l.category.id), [
        'commute',
        'savings',
        'wants',
        'family',
      ]);
    });
  });

  test('more onsite days push commute over its allocation', () {
    final line = lineFor(
      summarize(allocations: internAllocations(onsiteDays: 9)),
      'commute',
    );
    expect(line.actual, const Money(198000));
    expect(line.remaining, const Money(-22000));
    expect(line.status, CategoryStatus.over);
  });

  test('fewer workdays shrink income and percent amounts right away', () {
    final s = summarize(workdayCount: 10); // ₱7,000
    expect(s.totalIncome, const Money(700000));
    expect(lineFor(s, 'savings').allocated, const Money(210000));
    expect(lineFor(s, 'commute').allocated, const Money(176000));
    // 700,000 - 176,000 - 210,000 - 140,000 - 210,000 = -36,000
    expect(s.unallocated, const Money(-36000));
    expect(s.isOverAllocated, isTrue);
    expect(s.overAllocatedBy, const Money(36000));
    expect(lineFor(s, 'savings').target, const Money(210000));
  });

  test('toggle off: savings target is just its allocation', () {
    final s = summarize(periodBudget: budget(addUnallocated: false));
    expect(lineFor(s, 'savings').target, const Money(420000));
    expect(s.unallocated, const Money(104000));
  });

  test('spending, savings deposits, and status together', () {
    final s = summarize(
      transactions: [
        expense('wants', 260000, day(2026, 11, 10)),
        expense('family', 420000, day(2026, 11, 5)),
        expense('savings', 600000, day(2026, 11, 30)),
        income(100000, day(2026, 11, 15)), // one-off income
      ],
    );
    // Income now 1,500,000; percent amounts grow, commute stays fixed.
    expect(s.totalIncome, const Money(1500000));
    expect(lineFor(s, 'wants').allocated, const Money(300000));
    expect(lineFor(s, 'wants').status, CategoryStatus.ok); // 86.67%
    expect(lineFor(s, 'family').allocated, const Money(450000));
    expect(lineFor(s, 'family').status, CategoryStatus.nearLimit); // 93.33%
    final savingsLine = lineFor(s, 'savings');
    // 450,000 + (1,500,000 - 176,000 - 450,000 - 300,000 - 450,000)
    expect(savingsLine.target, const Money(574000));
    expect(savingsLine.actual, const Money(600000));
    expect(savingsLine.remaining, const Money(-26000));
    expect(savingsLine.progressBasisPoints, 10452);
    expect(savingsLine.status, CategoryStatus.inProgress);
  });

  test('savings after the period ends: behind or on target', () {
    final after = day(2026, 12, 3);
    final behind = summarize(
      today: after,
      transactions: [expense('savings', 500000, day(2026, 11, 30))],
    );
    expect(lineFor(behind, 'savings').status, CategoryStatus.behindTarget);

    final onTarget = summarize(
      today: after,
      transactions: [expense('savings', 524000, day(2026, 11, 30))],
    );
    expect(lineFor(onTarget, 'savings').status, CategoryStatus.onTarget);
  });

  test('an archived category with transactions still gets its line', () {
    final oldHobby = category('hobby', sortOrder: 4, archived: true);
    final s = summarize(
      categories: [...internCategories, oldHobby],
      transactions: [expense('hobby', 15000, day(2026, 11, 8))],
    );
    final line = lineFor(s, 'hobby');
    expect(line.actual, const Money(15000));
    expect(line.allocated, Money.zero);
    expect(line.progressBasisPoints, isNull);
    expect(line.status, CategoryStatus.over);
    expect(s.lines.last.category.id, 'hobby');
  });

  test('only uses the transactions it is given (deleted rows stay out)', () {
    final kept = expense('wants', 100000, day(2026, 11, 10));
    final softDeleted = expense('wants', 200000, day(2026, 11, 11));
    final withBoth = summarize(transactions: [kept, softDeleted]);
    final callerFiltered = summarize(transactions: [kept]);

    expect(lineFor(withBoth, 'wants').actual, const Money(300000));
    expect(lineFor(callerFiltered, 'wants').actual, const Money(100000));
  });

  test('transactions from other periods never leak in', () {
    final s = summarize(
      transactions: [
        expense('wants', 50000, day(2026, 11, 2)),
        expense('wants', 50000, day(2026, 12, 3)),
        income(999999, day(2026, 12, 3)),
      ],
    );
    expect(lineFor(s, 'wants').actual, Money.zero);
    expect(s.totalIncome, const Money(1400000));
  });

  test('new user: no categories, no allocations', () {
    final s = summarize(categories: [], allocations: []);
    expect(s.totalIncome, const Money(1400000));
    expect(s.totalAllocated, Money.zero);
    expect(s.unallocated, const Money(1400000));
    expect(s.lines, isEmpty);
  });

  test('zero income: percent allocations are zero, fixed still count', () {
    final s = summarize(workdayCount: 0);
    expect(s.totalIncome, Money.zero);
    expect(lineFor(s, 'savings').allocated, Money.zero);
    expect(lineFor(s, 'savings').target, Money.zero);
    expect(lineFor(s, 'savings').progressBasisPoints, isNull);
    expect(lineFor(s, 'wants').status, CategoryStatus.ok);
    expect(s.totalAllocated, const Money(176000));
    expect(s.overAllocatedBy, const Money(176000));
  });

  test('a category with no allocation has allocated zero', () {
    final s = summarize(
      allocations: [percent('savings', 3000)],
      transactions: [expense('wants', 1, day(2026, 11, 10))],
    );
    final line = lineFor(s, 'wants');
    expect(line.allocated, Money.zero);
    expect(line.status, CategoryStatus.over);
  });

  test('rounding drift is not over-allocation and never shows negative', () {
    // Income of 1 centavo split 50/50: each half rounds up to 1 centavo.
    final s = PeriodSummaryCalculator.calculate(
      period: nov,
      today: day(2026, 11, 20),
      categories: [category('a', sortOrder: 0), category('b', sortOrder: 1)],
      allocations: [percent('a', 5000), percent('b', 5000)],
      sources: [fixedSource('tip', 1)],
      periodIncomes: [incomeRow('tip', amountMinor: 1)],
      periodBudget: budget(),
      transactions: const [],
    );
    expect(s.totalIncome, const Money(1));
    expect(s.totalAllocated, const Money(2));
    expect(s.isOverAllocated, isFalse);
    expect(s.overAllocatedBy, Money.zero);
    expect(s.unallocated, Money.zero);
  });

  test('changing the source default does not change this period', () {
    // Same saved period row, source default raised to ₱800/day.
    final s = PeriodSummaryCalculator.calculate(
      period: nov,
      today: day(2026, 11, 20),
      categories: internCategories,
      allocations: internAllocations(),
      sources: [perDaySource('job', 80000, archived: true)],
      periodIncomes: [incomeRow('job', amountMinor: 70000, units: 20)],
      periodBudget: budget(),
      transactions: const [],
    );
    expect(s.totalIncome, const Money(1400000));
    expect(lineFor(s, 'savings').target, const Money(524000));
  });

  group('income lines', () {
    PeriodSummary withSources(
      List<IncomeSource> sources,
      List<PeriodIncome> rows, {
      List<Transaction> transactions = const [],
    }) => PeriodSummaryCalculator.calculate(
      period: nov,
      today: day(2026, 11, 20),
      categories: const [],
      allocations: const [],
      sources: sources,
      periodIncomes: rows,
      periodBudget: budget(),
      transactions: transactions,
    );

    test('one line per source with its entry and income, in given order', () {
      final s = withSources(
        [perDaySource('job', 70000), fixedSource('allowance', 500000)],
        [
          incomeRow('job', amountMinor: 70000, units: 20),
          incomeRow('allowance', amountMinor: 500000),
        ],
      );
      expect(s.incomeLines.map((l) => l.source.id), ['job', 'allowance']);
      expect(s.incomeLines[0].entry?.units, 20);
      expect(s.incomeLines[0].income, const Money(1400000));
      expect(s.incomeLines[1].income, const Money(500000));
    });

    // Entries exist only from a source's first to its last period, so an
    // active source with none here started later: no line, no income.
    test('an active source with no entry gets no line', () {
      final s = withSources([fixedSource('new', 100000)], const []);
      expect(s.incomeLines, isEmpty);
      expect(s.totalIncome, Money.zero);
    });

    test('an archived source shows only if it has an entry this period', () {
      final s = withSources(
        [
          fixedSource('old', 100000, archived: true),
          fixedSource('gone', 100000, archived: true),
        ],
        [incomeRow('old', amountMinor: 90000)],
      );
      expect(s.incomeLines.map((l) => l.source.id), ['old']);
      expect(s.totalIncome, const Money(90000));
    });

    test('one-off income is reported on its own and counted in the total', () {
      final s = withSources(
        [fixedSource('allowance', 500000)],
        [incomeRow('allowance', amountMinor: 500000)],
        transactions: [
          income(25000, day(2026, 11, 5)),
          income(10000, day(2026, 12, 2)),
          income(99900, day(2026, 12, 3)),
          expense('wants', 30000, day(2026, 11, 6)),
        ],
      );
      expect(s.oneOffIncome, const Money(35000));
      expect(s.totalIncome, const Money(535000));
    });
  });

  test('hasAllocation tells "not set" apart from an allocation of zero', () {
    final s = summarize(
      allocations: [percent('wants', 0), percent('savings', 3000)],
    );
    expect(lineFor(s, 'wants').hasAllocation, isTrue);
    expect(lineFor(s, 'family').hasAllocation, isFalse);
    expect(lineFor(s, 'family').allocated, Money.zero);
    expect(lineFor(s, 'savings').hasAllocation, isTrue);
  });

  group('hasTotals', () {
    bool hasTotals({
      List<PeriodIncome> rows = const [],
      List<Allocation> allocations = const [],
      List<Transaction> transactions = const [],
    }) => PeriodSummaryCalculator.calculate(
      period: nov,
      today: day(2026, 11, 20),
      categories: internCategories,
      allocations: allocations,
      sources: [perDaySource('job', 70000)],
      periodIncomes: rows,
      periodBudget: budget(),
      transactions: transactions,
    ).hasTotals;

    test('false when every total is zero', () {
      expect(hasTotals(), isFalse);
      // Percentages of no income, and a fixed zero, come to nothing.
      expect(hasTotals(allocations: [percent('wants', 2000)]), isFalse);
      expect(hasTotals(allocations: [fixed('wants', 0)]), isFalse);
      // An expense is not part of these totals.
      expect(
        hasTotals(transactions: [expense('wants', 100, day(2026, 11, 5))]),
        isFalse,
      );
    });

    test('true with a source entry, even before any workdays', () {
      expect(hasTotals(rows: [incomeRow('job', amountMinor: 70000)]), isTrue);
    });

    test('true with one-off income', () {
      expect(hasTotals(transactions: [income(1, day(2026, 11, 5))]), isTrue);
    });

    test('true with a fixed allocation and no income', () {
      expect(hasTotals(allocations: [fixed('wants', 1)]), isTrue);
    });
  });
}
