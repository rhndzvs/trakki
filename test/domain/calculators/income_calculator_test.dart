import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/income_calculator.dart';

import 'test_fixtures.dart';

void main() {
  group('incomeForSource', () {
    test('fixed source gives its amount', () {
      expect(
        IncomeCalculator.incomeForSource(fixedSource('s', 500000), nov, []),
        const Money(500000),
      );
    });

    test('per-day source gives rate × workdays (PRD 6.5: 700 × 20)', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          workdays('s', 20),
        ]),
        const Money(1400000),
      );
    });

    test('per-day source with no workday entry gives zero', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, []),
        Money.zero,
      );
    });

    test('per-day source with null units gives zero', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          workdays('s', null),
        ]),
        Money.zero,
      );
    });

    test('per-day source only uses this period\'s entry', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          workdays('s', 22, periodKey: '2026-12'),
        ]),
        Money.zero,
      );
    });

    test('zero workdays gives zero', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          workdays('s', 0),
        ]),
        Money.zero,
      );
    });

    test('a workday entry for another source is not used', () {
      expect(
        IncomeCalculator.incomeForSource(perDaySource('s', 70000), nov, [
          workdays('other', 20),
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
        periodIncomes: [workdays('job', 20)],
        transactions: [income(50000, day(2026, 11, 15))],
      );
      expect(total, const Money(1400000 + 200000 + 50000));
    });

    test('ignores expense transactions', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [fixedSource('s', 100000)],
        periodIncomes: [],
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

    // Current behavior, on purpose: the caller decides which sources apply.
    // See the summary note about archived fixed sources and history.
    test('counts archived sources it is given', () {
      final total = IncomeCalculator.totalIncome(
        period: nov,
        sources: [fixedSource('old', 300000, archived: true)],
        periodIncomes: [],
        transactions: [],
      );
      expect(total, const Money(300000));
    });
  });
}
