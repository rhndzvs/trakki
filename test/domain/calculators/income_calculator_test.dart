import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/income_calculator.dart';

import 'test_fixtures.dart';

void main() {
  group('incomeForSource', () {
    test('fixed source gives the amount saved for the period', () {
      expect(
        IncomeCalculator.incomeForSource(fixedSource('s', 500000), nov, [
          incomeRow('s', amountMinor: 500000),
        ]),
        const Money(500000),
      );
    });

    test('per-day source gives the period rate × workdays (PRD 6.5)', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          incomeRow('s', amountMinor: 70000, units: 20),
        ]),
        const Money(1400000),
      );
    });

    test('uses the period amount, never the source\'s current amount', () {
      // The source's default changed to 80000 after this period was saved.
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 80000), nov, [
          incomeRow('s', amountMinor: 70000, units: 20),
        ]),
        const Money(1400000),
      );
      expect(
        IncomeCalculator.incomeForSource(fixedSource('f', 999999), nov, [
          incomeRow('f', amountMinor: 500000),
        ]),
        const Money(500000),
      );
    });

    test('a source with no entry for the period contributes zero', () {
      expect(
        IncomeCalculator.incomeForSource(fixedSource('s', 500000), nov, []),
        Money.zero,
      );
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, []),
        Money.zero,
      );
    });

    test('per-day entry with empty workdays gives zero', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          incomeRow('s', amountMinor: 70000),
        ]),
        Money.zero,
      );
    });

    test('zero workdays gives zero', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          incomeRow('s', amountMinor: 70000, units: 0),
        ]),
        Money.zero,
      );
    });

    test('only this period\'s entry is used', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          incomeRow('s', amountMinor: 70000, units: 22, periodKey: '2026-12'),
        ]),
        Money.zero,
      );
    });

    test('an entry for another source is not used', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          incomeRow('other', amountMinor: 70000, units: 20),
        ]),
        Money.zero,
      );
    });
  });

  group('totalIncome', () {
    test('sums every source plus income transactions in the period', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [perDaySource('job', 70000), fixedSource('allowance', 200000)],
        periodIncomes: [
          incomeRow('job', amountMinor: 70000, units: 20),
          incomeRow('allowance', amountMinor: 200000),
        ],
        transactions: [income(50000, day(2026, 11, 15))],
      );
      expect(total, const Money(1400000 + 200000 + 50000));
    });

    test('a fixed amount counts once per payday', () {
      expect(
        IncomeCalculator.incomeForSource(fixedSource('s', 1), nov, [
          incomeRow('s', amountMinor: 700000).copyWith(timesPaid: 2),
        ]),
        const Money(1400000),
      );
    });

    test('received pay is left out here, and is all that counts as '
        'received', () {
      final pay = income(
        680000,
        day(2026, 11, 15),
      ).copyWith(incomeSourceId: 's');
      final gift = income(50000, day(2026, 11, 15));
      final late = income(999, day(2026, 12, 3)).copyWith(incomeSourceId: 's');
      final transactions = [pay, gift, late, expense('w', 5, pay.occurredOn)];
      expect(
        IncomeCalculator.totalIncome(
          period: nov,
          sources: [fixedSource('s', 700000)],
          periodIncomes: [incomeRow('s', amountMinor: 700000)],
          transactions: transactions,
        ),
        const Money(750000),
      );
      expect(
        IncomeCalculator.receivedIncome(nov, transactions),
        const Money(730000),
      );
    });

    test('ignores expense transactions', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [fixedSource('s', 100000)],
        periodIncomes: [incomeRow('s', amountMinor: 100000)],
        transactions: [expense('wants', 30000, day(2026, 11, 15))],
      );
      expect(total, const Money(100000));
    });

    test('counts income on the first and last day, not the days outside', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [],
        periodIncomes: [],
        transactions: [
          income(1, day(2026, 11, 2)), // day before
          income(10, day(2026, 11, 3)), // first day
          income(100, day(2026, 12, 2)), // last day
          income(1000, day(2026, 12, 3)), // day after
        ],
      );
      expect(total, const Money(110));
    });

    test('zero income when there is nothing', () {
      expect(
        IncomeCalculator.totalIncome(
          period: nov,
          sources: [],
          periodIncomes: [],
          transactions: [],
        ),
        Money.zero,
      );
    });

    test('an archived source with an entry still counts', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [
          fixedSource('old', 300000, archived: true),
          perDaySource('gig', 50000, archived: true),
        ],
        periodIncomes: [
          incomeRow('old', amountMinor: 300000),
          incomeRow('gig', amountMinor: 50000, units: 4),
        ],
        transactions: [],
      );
      expect(total, const Money(500000));
    });

    test('an entry whose source is not given contributes zero', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [],
        periodIncomes: [incomeRow('unknown', amountMinor: 300000)],
        transactions: [],
      );
      expect(total, Money.zero);
    });
  });
}
