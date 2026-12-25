import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/balance.dart';
import 'package:trakki/domain/calculators/balance_change.dart';
import 'package:trakki/domain/calculators/period_summary_batch.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/period_income.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

final _categories = [
  category('Wants'),
  category('Savings', kind: CategoryKind.savings, sortOrder: 1),
  category('Commute', kind: CategoryKind.rateQuantity, sortOrder: 2),
];

/// The change on [today], for the period that contains it.
BalanceChange? _change({
  required DateTime today,
  int startDay = 1,
  List<IncomeSource> sources = const [],
  List<PeriodIncome> incomes = const [],
  List<Allocation> allocations = const [],
  List<Transaction> transactions = const [],
}) {
  final current = PeriodSummaryBatch.build(
    periods: [BudgetPeriod.containing(today, startDay)],
    today: today,
    categories: _categories,
    sources: sources,
    allocations: allocations,
    periodIncomes: incomes,
    periodBudgets: const [],
    transactions: transactions,
  ).single;
  return BalanceChange.from(
    current: current,
    today: today,
    categories: _categories,
    sources: sources,
    allocations: allocations,
    periodIncomes: incomes,
    periodBudgets: const [],
    transactions: transactions,
  );
}

void main() {
  group('the same day of the period before', () {
    for (final (name, startDay, today, expected) in [
      ('the first day', 1, day(2026, 12, 1), day(2026, 11, 1)),
      ('day 26', 1, day(2026, 12, 26), day(2026, 11, 26)),
      ('day 31 after a month of 30', 1, day(2026, 12, 31), day(2026, 11, 30)),
      ('day 30 after February', 1, day(2027, 3, 30), day(2027, 2, 28)),
      ('the last day of February', 1, day(2027, 2, 28), day(2027, 1, 28)),
      ('across a new year', 1, day(2027, 1, 5), day(2026, 12, 5)),
      ('start day 3', 3, day(2026, 11, 20), day(2026, 10, 20)),
      // Nov 3 + 29 days is Dec 2, and October's period has 31 days.
      ('start day 3, last day', 3, day(2026, 12, 2), day(2026, 11, 1)),
    ]) {
      test(name, () {
        expect(
          BalanceChange.sameDayBefore(
            BudgetPeriod.containing(today, startDay),
            today,
          ),
          expected,
        );
      });
    }
  });

  final today = day(2026, 12, 10);
  final salary = [fixedSource('Job', 1000000)];
  final paidBoth = [
    incomeRow('Job', amountMinor: 1000000),
    incomeRow('Job', amountMinor: 1000000, periodKey: '2026-12'),
  ];

  test('spending less by the same day is up', () {
    final change = _change(
      today: today,
      sources: salary,
      incomes: paidBoth,
      transactions: [
        expense('Wants', 200000, day(2026, 11, 10)),
        expense('Wants', 80000, day(2026, 12, 9)),
      ],
    )!;
    expect(change.amount, const Money(120000));
    expect(change.isUp, isTrue);
    expect(change.previous.key, '2026-11');
  });

  test('spending more is down', () {
    final change = _change(
      today: today,
      sources: salary,
      incomes: paidBoth,
      transactions: [expense('Wants', 30000, day(2026, 12, 9))],
    )!;
    expect(change.amount, const Money(-30000));
    expect(change.isUp, isFalse);
  });

  test('what came after that day last time does not count', () {
    expect(
      _change(
        today: today,
        sources: salary,
        incomes: paidBoth,
        transactions: [
          expense('Wants', 500000, day(2026, 11, 11)),
          income(700000, day(2026, 11, 30)),
          expense('Wants', 30000, day(2026, 12, 9)),
        ],
      )!.amount,
      const Money(-30000),
    );
  });

  test('money saved is not spent, in either period', () {
    expect(
      _change(
        today: today,
        sources: salary,
        incomes: paidBoth,
        transactions: [
          expense('Savings', 300000, day(2026, 11, 5)),
          expense('Savings', 100000, day(2026, 12, 5)),
        ],
      ),
      isNull,
    );
  });

  group('amounts with no date count in full from the first day', () {
    test('pay per day', () {
      expect(
        _change(
          today: day(2026, 12, 1),
          sources: [perDaySource('Job', 70000)],
          incomes: [
            incomeRow('Job', amountMinor: 70000, units: 20),
            incomeRow(
              'Job',
              amountMinor: 70000,
              units: 18,
              periodKey: '2026-12',
            ),
          ],
        )!.amount,
        const Money(-140000), // two workdays fewer
      );
    });

    test('per-unit costs', () {
      Allocation commute(String key, int days) => fixed(
        'Commute',
        0,
        periodKey: key,
        units: days,
        unitRate: const Money(22000),
      );
      expect(
        _change(
          today: day(2026, 12, 1),
          sources: salary,
          incomes: paidBoth,
          allocations: [commute('2026-11', 8), commute('2026-12', 5)],
        )!.amount,
        const Money(66000), // three onsite days fewer
      );
    });
  });

  test('today equals the big number minus last time', () {
    final transactions = [
      expense('Wants', 1200000, day(2026, 12, 9)),
      expense('Wants', 100000, day(2026, 11, 9)),
    ];
    final current = PeriodSummaryBatch.build(
      periods: [BudgetPeriod.fromKey('2026-12', 1)],
      today: today,
      categories: _categories,
      sources: salary,
      allocations: const [],
      periodIncomes: paidBoth,
      periodBudgets: const [],
      transactions: transactions,
    ).single;
    final change = _change(
      today: today,
      sources: salary,
      incomes: paidBoth,
      transactions: transactions,
    )!;
    expect(
      Balance.from(current).amount - change.amount,
      const Money(900000), // November on its day 10
    );
  });

  group('a source paid per day', () {
    BalanceChange? withWorkdays({int? november, int? december}) => _change(
      today: today,
      // A second, fixed source, so both periods always have income.
      sources: [...salary, perDaySource('Shift', 70000)],
      incomes: [
        ...paidBoth,
        incomeRow('Shift', amountMinor: 70000, units: november),
        incomeRow(
          'Shift',
          amountMinor: 70000,
          units: december,
          periodKey: '2026-12',
        ),
      ],
      transactions: [expense('Wants', 30000, day(2026, 12, 9))],
    );

    test('no workdays this period: hidden', () {
      expect(withWorkdays(november: 20), isNull);
    });

    test('no workdays the period before: hidden', () {
      expect(withWorkdays(december: 20), isNull);
    });

    test('no workdays in both: hidden', () {
      expect(withWorkdays(), isNull);
    });

    test('workdays in both: shown', () {
      expect(
        withWorkdays(november: 20, december: 20)!.amount,
        const Money(-30000),
      );
    });

    test('a typed 0 is not missing', () {
      expect(
        withWorkdays(november: 1, december: 0)!.amount,
        const Money(-100000),
      );
    });

    test('a source that started this period misses nothing before', () {
      expect(
        _change(
          today: today,
          sources: [...salary, perDaySource('Shift', 70000)],
          incomes: [
            ...paidBoth,
            incomeRow(
              'Shift',
              amountMinor: 70000,
              units: 2,
              periodKey: '2026-12',
            ),
          ],
        )!.amount,
        const Money(140000),
      );
    });
  });

  group('nothing to show', () {
    test('the period before has no data', () {
      expect(
        _change(
          today: today,
          sources: salary,
          incomes: [paidBoth.last],
          transactions: [expense('Wants', 30000, day(2026, 12, 9))],
        ),
        isNull,
      );
    });

    test('the period before had none yet by that day', () {
      expect(
        _change(
          today: today,
          transactions: [
            expense('Wants', 30000, day(2026, 11, 25)),
            expense('Wants', 10000, day(2026, 12, 9)),
          ],
        ),
        isNull,
      );
    });

    test('data only two periods back', () {
      expect(
        _change(
          today: today,
          transactions: [
            expense('Wants', 30000, day(2026, 10, 5)),
            expense('Wants', 10000, day(2026, 12, 9)),
          ],
        ),
        isNull,
      );
    });

    test('no change', () {
      expect(_change(today: today, sources: salary, incomes: paidBoth), isNull);
    });
  });
}
