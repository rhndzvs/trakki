import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/plan_check.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/validators/input_validators.dart';

import 'test_fixtures.dart';

/// The Intern starter plan: ₱1,760 fixed plus 30% + 20% + 30% = 80%.
List<Allocation> intern() => [
  fixed('commute', 176000, units: 8),
  percent('savings', 3000),
  percent('wants', 2000),
  percent('family', 3000),
];

PlanCheck checkWants(
  AllocationMode mode,
  int value, {
  int income = 1400000,
  List<Allocation>? allocations,
}) => PlanChecker.check(
  periodKey: '2026-11',
  allocations: allocations ?? intern(),
  totalIncome: Money(income),
  categoryId: 'wants',
  mode: mode,
  value: value,
);

void main() {
  test('allowed: Wants 20% → 25% still fits ₱14,000', () {
    final c = checkWants(AllocationMode.percent, 2500);
    expect(c.allowed, isTrue);
    expect(c.amount, const Money(350000));
    expect(c.totalAllocated, const Money(1366000));
    expect(c.unallocated, const Money(34000));
    expect(c.isOverAllocated, isFalse);
    expect(c.overAllocatedBy, Money.zero);
  });

  test('blocked: Wants 30% puts the plan ₱360.00 over', () {
    final c = checkWants(AllocationMode.percent, 3000);
    expect(c.allowed, isFalse);
    expect(c.isOverAllocated, isTrue);
    expect(c.overAllocatedBy, const Money(36000));
    expect(c.wasOverAllocatedBy, Money.zero);
  });

  test('exactly 100% (percent only) is allowed', () {
    final c = checkWants(
      AllocationMode.percent,
      4000,
      allocations: [
        percent('savings', 3000),
        percent('wants', 2000),
        percent('family', 3000),
      ],
    );
    expect(c.allowed, isTrue);
    expect(c.isOverAllocated, isFalse);
    expect(c.unallocated, Money.zero);
  });

  test('one centavo over on a fixed amount is blocked', () {
    // Everything else is 80% + ₱1,760 = ₱12,960, leaving ₱1,040.00.
    final atLimit = checkWants(AllocationMode.fixed, 104000 + 280000);
    expect(atLimit.allowed, isTrue);
    expect(atLimit.unallocated, Money.zero);

    final over = checkWants(AllocationMode.fixed, 104000 + 280000 + 1);
    expect(over.allowed, isFalse);
    expect(over.overAllocatedBy, const Money(1));
  });

  group('already over (income dropped to ₱7,000)', () {
    // 80% of ₱7,000 = ₱5,600, plus ₱1,760 = ₱7,360: ₱360.00 over.
    test('a change that lowers the excess is allowed, even if still over', () {
      final c = checkWants(AllocationMode.percent, 1500, income: 700000);
      expect(c.wasOverAllocatedBy, const Money(36000));
      expect(c.overAllocatedBy, const Money(1000));
      expect(c.isOverAllocated, isTrue);
      expect(c.allowed, isTrue);
    });

    test('a change that makes it worse is blocked', () {
      final c = checkWants(AllocationMode.percent, 2100, income: 700000);
      expect(c.overAllocatedBy, const Money(43000));
      expect(c.allowed, isFalse);
    });

    test('keeping the same excess is blocked', () {
      // Wants 20% (₱1,400) swapped for the same fixed ₱1,400.
      final c = checkWants(AllocationMode.fixed, 140000, income: 700000);
      expect(c.overAllocatedBy, const Money(36000));
      expect(c.allowed, isFalse);
    });

    test('no change at all is allowed (quantity-only save)', () {
      final c = checkWants(AllocationMode.percent, 2000, income: 700000);
      expect(c.isOverAllocated, isTrue);
      expect(c.allowed, isTrue);
    });
  });

  test('zero income: percent is fine, any fixed amount is over', () {
    final percentOnly = PlanChecker.check(
      periodKey: '2026-11',
      allocations: [percent('savings', 3000)],
      totalIncome: Money.zero,
      categoryId: 'wants',
      mode: AllocationMode.percent,
      value: 2000,
    );
    expect(percentOnly.allowed, isTrue);
    expect(percentOnly.amount, Money.zero);

    final fixedAmount = PlanChecker.check(
      periodKey: '2026-11',
      allocations: [percent('savings', 3000)],
      totalIncome: Money.zero,
      categoryId: 'wants',
      mode: AllocationMode.fixed,
      value: 100,
    );
    expect(fixedAmount.allowed, isFalse);
    expect(fixedAmount.overAllocatedBy, const Money(100));
  });

  test('a new allocation for a category without one', () {
    final c = PlanChecker.check(
      periodKey: '2026-11',
      allocations: [percent('savings', 3000)],
      totalIncome: const Money(1000000),
      categoryId: 'wants',
      mode: AllocationMode.fixed,
      value: 50000,
    );
    expect(c.allowed, isTrue);
    expect(c.totalAllocated, const Money(350000));
  });

  test('invalid values are blocked with the validator error', () {
    expect(
      checkWants(AllocationMode.percent, 10001).validationError,
      ValidationError.percentOutOfRange,
    );
    expect(checkWants(AllocationMode.percent, 10001).allowed, isFalse);
    expect(
      checkWants(AllocationMode.fixed, -1).validationError,
      ValidationError.fixedNegative,
    );
    expect(checkWants(AllocationMode.fixed, -1).allowed, isFalse);
  });

  test('other periods never count', () {
    final c = checkWants(
      AllocationMode.percent,
      2000,
      allocations: [
        ...intern(),
        fixed('wants', 9999999, periodKey: '2026-12'),
      ],
    );
    expect(c.isOverAllocated, isFalse);
    expect(c.totalAllocated, const Money(1296000));
  });
}
