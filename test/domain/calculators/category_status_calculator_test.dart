import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';

import 'test_fixtures.dart';

void main() {
  group('actual', () {
    final wants = category('wants');
    final savings = category('savings', kind: CategoryKind.savings);
    final commute = category(
      'commute',
      kind: CategoryKind.rateQuantity,
      unitRate: const Money(22000),
    );

    test('spending sums its expenses in the period', () {
      final actual = CategoryStatusCalculator.actual(
        category: wants,
        period: nov,
        allocation: null,
        transactions: [
          expense('wants', 10000, day(2026, 11, 10)),
          expense('wants', 2550, day(2026, 11, 20)),
          expense('other', 99999, day(2026, 11, 10)), // other category
          income(50000, day(2026, 11, 10)), // income, no category
        ],
      );
      expect(actual, const Money(12550));
    });

    test('savings sums deposits (expense type) in the period', () {
      final actual = CategoryStatusCalculator.actual(
        category: savings,
        period: nov,
        allocation: null,
        transactions: [expense('savings', 100000, day(2026, 11, 30))],
      );
      expect(actual, const Money(100000));
    });

    test('first and last day of a start-day-3 period count', () {
      final actual = CategoryStatusCalculator.actual(
        category: wants,
        period: nov,
        allocation: null,
        transactions: [
          expense('wants', 1, day(2026, 11, 2)), // day before
          expense('wants', 10, day(2026, 11, 3)), // first day
          expense('wants', 100, day(2026, 12, 2)), // last day
          expense('wants', 1000, day(2026, 12, 3)), // day after
        ],
      );
      expect(actual, const Money(110));
    });

    test('rate × quantity is rate × units and ignores transactions', () {
      final actual = CategoryStatusCalculator.actual(
        category: commute,
        period: nov,
        allocation: fixed(
          'commute',
          176000,
          units: 8,
          unitRate: const Money(22000),
        ),
        transactions: [expense('commute', 50000, day(2026, 11, 10))],
      );
      expect(actual, const Money(176000));
    });

    test('rate × quantity uses the allocation rate, never the category', () {
      // The category's default moved to ₱250; this period was priced at ₱220.
      final actual = CategoryStatusCalculator.actual(
        category: category(
          'commute',
          kind: CategoryKind.rateQuantity,
          unitRate: const Money(25000),
        ),
        period: nov,
        allocation: fixed(
          'commute',
          176000,
          units: 8,
          unitRate: const Money(22000),
        ),
        transactions: const [],
      );
      expect(actual, const Money(176000));
    });

    test(
      'rate × quantity with no units, no allocation, or no rate is zero',
      () {
        expect(
          CategoryStatusCalculator.actual(
            category: commute,
            period: nov,
            allocation: fixed('commute', 176000, unitRate: const Money(22000)),
            transactions: [],
          ),
          Money.zero,
        );
        expect(
          CategoryStatusCalculator.actual(
            category: commute,
            period: nov,
            allocation: null,
            transactions: [],
          ),
          Money.zero,
        );
        // The category has a default rate, but this period has none: the
        // default is never used as a fallback here.
        expect(
          CategoryStatusCalculator.actual(
            category: commute,
            period: nov,
            allocation: fixed('commute', 100, units: 5),
            transactions: [],
          ),
          Money.zero,
        );
      },
    );

    test('uses only the transactions it is given', () {
      final kept = expense('wants', 1000, day(2026, 11, 10));
      final dropped = expense('wants', 5000, day(2026, 11, 11));

      Money actualOf(List<Transaction> list) => CategoryStatusCalculator.actual(
        category: wants,
        period: nov,
        allocation: null,
        transactions: list,
      );

      expect(actualOf([kept, dropped]), const Money(6000));
      // A caller that filtered `dropped` out (for example soft-deleted)
      // gets a total without it; the calculator adds nothing back.
      expect(actualOf([kept]), const Money(1000));
    });
  });

  group('remaining and progress', () {
    test('remaining can be negative', () {
      expect(
        CategoryStatusCalculator.remaining(
          const Money(1000),
          const Money(1500),
        ),
        const Money(-500),
      );
    });

    test('progress is whole basis points, not clamped', () {
      expect(
        CategoryStatusCalculator.progressBasisPoints(
          const Money(1500),
          const Money(1000),
        ),
        15000,
      );
      expect(
        CategoryStatusCalculator.progressBasisPoints(
          const Money(899900),
          const Money(1000000),
        ),
        8999,
      );
    });

    test('progress is null when the base is zero', () {
      expect(
        CategoryStatusCalculator.progressBasisPoints(Money.zero, Money.zero),
        isNull,
      );
      expect(
        CategoryStatusCalculator.progressBasisPoints(
          const Money(500),
          Money.zero,
        ),
        isNull,
      );
    });
  });

  group('spendingStatus boundaries (allocated ₱10,000.00)', () {
    const allocated = Money(1000000);

    CategoryStatus status(int actualMinor) =>
        CategoryStatusCalculator.spendingStatus(Money(actualMinor), allocated);

    test('89.99% is ok', () => expect(status(899900), CategoryStatus.ok));
    test(
      'one centavo under 90% is ok',
      () => expect(status(899999), CategoryStatus.ok),
    );
    test(
      'exactly 90% is near limit',
      () => expect(status(900000), CategoryStatus.nearLimit),
    );
    test(
      '99.99% is near limit',
      () => expect(status(999900), CategoryStatus.nearLimit),
    );
    test(
      'one centavo under 100% is near limit',
      () => expect(status(999999), CategoryStatus.nearLimit),
    );
    test(
      'exactly 100% is at limit',
      () => expect(status(1000000), CategoryStatus.atLimit),
    );
    test('100.01% is over', () => expect(status(1000100), CategoryStatus.over));
    test(
      'one centavo over is over',
      () => expect(status(1000001), CategoryStatus.over),
    );
    test('nothing spent is ok', () => expect(status(0), CategoryStatus.ok));

    test('90% boundary is exact on amounts that do not divide evenly', () {
      // 90% of 333 centavos is 299.7: 299 is under, 300 is at or above.
      expect(
        CategoryStatusCalculator.spendingStatus(
          const Money(299),
          const Money(333),
        ),
        CategoryStatus.ok,
      );
      expect(
        CategoryStatusCalculator.spendingStatus(
          const Money(300),
          const Money(333),
        ),
        CategoryStatus.nearLimit,
      );
    });

    test('zero allocated: ok with nothing spent, over with anything', () {
      expect(
        CategoryStatusCalculator.spendingStatus(Money.zero, Money.zero),
        CategoryStatus.ok,
      );
      expect(
        CategoryStatusCalculator.spendingStatus(const Money(1), Money.zero),
        CategoryStatus.over,
      );
    });
  });

  group('savingsStatus', () {
    const target = Money(524000);
    // nov ends Dec 2, 2026.

    CategoryStatus status(int actualMinor, DateTime today) =>
        CategoryStatusCalculator.savingsStatus(
          actual: Money(actualMinor),
          target: target,
          period: nov,
          today: today,
        );

    test('in progress before the period ends, whatever the amount', () {
      expect(status(0, day(2026, 11, 20)), CategoryStatus.inProgress);
      expect(status(999999999, day(2026, 11, 20)), CategoryStatus.inProgress);
    });

    test('still in progress on the last day, even late in the day', () {
      expect(status(0, day(2026, 12, 2)), CategoryStatus.inProgress);
      expect(
        status(0, DateTime.utc(2026, 12, 2, 23, 59)),
        CategoryStatus.inProgress,
      );
    });

    test('the day after: behind target when below', () {
      expect(status(523999, day(2026, 12, 3)), CategoryStatus.behindTarget);
    });

    test('the day after: on target when equal or above', () {
      expect(status(524000, day(2026, 12, 3)), CategoryStatus.onTarget);
      expect(status(900000, day(2026, 12, 3)), CategoryStatus.onTarget);
    });

    test('never over or at limit, even far above target', () {
      for (final today in [day(2026, 11, 20), day(2027, 1, 1)]) {
        final s = status(999999999, today);
        expect(s, isNot(CategoryStatus.over));
        expect(s, isNot(CategoryStatus.atLimit));
        expect(s, isNot(CategoryStatus.nearLimit));
      }
    });

    test('zero target after the period ends is on target', () {
      expect(
        CategoryStatusCalculator.savingsStatus(
          actual: Money.zero,
          target: Money.zero,
          period: nov,
          today: day(2026, 12, 3),
        ),
        CategoryStatus.onTarget,
      );
    });
  });
}
