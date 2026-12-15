import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/calculators/budget_calculator.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/period_budget.dart';

import 'test_fixtures.dart';

void main() {
  const income = Money(1400000);

  group('allocatedAmount', () {
    test('percent uses Money.percent of total income', () {
      expect(
        BudgetCalculator.allocatedAmount(percent('s', 3000), income),
        const Money(420000),
      );
    });

    test('fixed uses the fixed amount whatever the income', () {
      expect(
        BudgetCalculator.allocatedAmount(fixed('c', 176000), income),
        const Money(176000),
      );
      expect(
        BudgetCalculator.allocatedAmount(fixed('c', 176000), Money.zero),
        const Money(176000),
      );
    });

    test('zero income makes percent allocations zero', () {
      expect(
        BudgetCalculator.allocatedAmount(percent('s', 3000), Money.zero),
        Money.zero,
      );
    });

    test('a zero allocation is zero', () {
      expect(
        BudgetCalculator.allocatedAmount(percent('s', 0), income),
        Money.zero,
      );
      expect(
        BudgetCalculator.allocatedAmount(fixed('s', 0), income),
        Money.zero,
      );
    });
  });

  group('allocatedFor', () {
    test('a category with no allocation has zero', () {
      expect(
        BudgetCalculator.allocatedFor('none', '2026-11', [
          percent('s', 3000),
        ], income),
        Money.zero,
      );
    });

    test('ignores allocations for other periods', () {
      expect(
        BudgetCalculator.allocatedFor('s', '2026-11', [
          percent('s', 3000, periodKey: '2026-12'),
        ], income),
        Money.zero,
      );
    });
  });

  group('totals', () {
    test('no allocations: everything is unallocated', () {
      final allocated = BudgetCalculator.totalAllocated('2026-11', [], income);
      final left = BudgetCalculator.unallocated(income, allocated);
      expect(allocated, Money.zero);
      expect(left, income);
      expect(BudgetCalculator.isOverAllocated(left), isFalse);
      expect(BudgetCalculator.overAllocatedBy(left), Money.zero);
    });

    test('percent allocations over 100% are over-allocated by the excess', () {
      final allocations = [percent('a', 6000), percent('b', 5000)];
      final allocated = BudgetCalculator.totalAllocated(
        '2026-11',
        allocations,
        income,
      );
      final left = BudgetCalculator.unallocated(income, allocated);
      expect(allocated, const Money(1540000));
      expect(left, const Money(-140000));
      expect(BudgetCalculator.isOverAllocated(left), isTrue);
      expect(BudgetCalculator.overAllocatedBy(left), const Money(140000));
    });

    test('a fixed allocation larger than income is over-allocated', () {
      final allocated = BudgetCalculator.totalAllocated('2026-11', [
        fixed('rent', 1500000),
      ], income);
      final left = BudgetCalculator.unallocated(income, allocated);
      expect(BudgetCalculator.overAllocatedBy(left), const Money(100000));
    });

    test('exactly 100% is not over-allocated', () {
      final allocated = BudgetCalculator.totalAllocated('2026-11', [
        percent('a', 10000),
      ], income);
      final left = BudgetCalculator.unallocated(income, allocated);
      expect(left, Money.zero);
      expect(BudgetCalculator.isOverAllocated(left), isFalse);
    });

    test('zero income with fixed allocations is over-allocated', () {
      final allocated = BudgetCalculator.totalAllocated('2026-11', [
        fixed('c', 176000),
        percent('s', 3000),
      ], Money.zero);
      final left = BudgetCalculator.unallocated(Money.zero, allocated);
      expect(allocated, const Money(176000));
      expect(BudgetCalculator.overAllocatedBy(left), const Money(176000));
    });

    test('one-centavo rounding difference lands in unallocated', () {
      // 33.33% of 100 centavos rounds to 33 each time: 99 allocated.
      const tiny = Money(100);
      final allocations = [
        percent('a', 3333),
        percent('b', 3333),
        percent('c', 3334),
      ];
      final allocated = BudgetCalculator.totalAllocated(
        '2026-11',
        allocations,
        tiny,
      );
      expect(allocated, const Money(99));
      expect(BudgetCalculator.unallocated(tiny, allocated), const Money(1));
    });

    test('rounding can also push allocated one centavo over income', () {
      // 50% of 1 centavo rounds up to 1, twice.
      const oneCentavo = Money(1);
      final allocated = BudgetCalculator.totalAllocated('2026-11', [
        percent('a', 5000),
        percent('b', 5000),
      ], oneCentavo);
      expect(allocated, const Money(2));
      expect(
        BudgetCalculator.unallocated(oneCentavo, allocated),
        const Money(-1),
      );
    });

    test('ignores allocations from other periods', () {
      final allocated = BudgetCalculator.totalAllocated('2026-11', [
        percent('a', 3000),
        percent('a', 9000, periodKey: '2026-12'),
      ], income);
      expect(allocated, const Money(420000));
    });
  });

  group('savingsTarget', () {
    final savings = category(
      'savings',
      kind: CategoryKind.savings,
      sortOrder: 1,
    );
    final wants = category('wants', sortOrder: 2);
    final categories = [savings, wants];
    final allocations = [percent('savings', 3000), percent('wants', 2000)];
    // Unallocated: 1,400,000 - 420,000 - 280,000 = 700,000.

    Money target({
      required PeriodBudget? periodBudget,
      List<Allocation>? allocs,
      List<Category>? cats,
      Category? forCategory,
    }) => BudgetCalculator.savingsTarget(
      category: forCategory ?? savings,
      periodKey: '2026-11',
      categories: cats ?? categories,
      allocations: allocs ?? allocations,
      totalIncome: income,
      periodBudget: periodBudget,
    );

    test('adds unallocated when the toggle is on', () {
      expect(target(periodBudget: budget()), const Money(1120000));
    });

    test('no bonus when the toggle is off', () {
      expect(
        target(periodBudget: budget(addUnallocated: false)),
        const Money(420000),
      );
    });

    test('no budget row yet means the default: toggle on', () {
      expect(target(periodBudget: null), const Money(1120000));
    });

    test('no bonus when unallocated is negative', () {
      expect(
        target(
          periodBudget: budget(),
          allocs: [percent('savings', 3000), percent('wants', 8000)],
        ),
        const Money(420000),
      );
    });

    test('no bonus when unallocated is exactly zero', () {
      expect(
        target(
          periodBudget: budget(),
          allocs: [percent('savings', 3000), percent('wants', 7000)],
        ),
        const Money(420000),
      );
    });

    test('a savings category with no allocation gets only the bonus', () {
      expect(
        target(periodBudget: budget(), allocs: [percent('wants', 2000)]),
        const Money(1120000),
      );
    });

    group('two savings categories', () {
      final emergency = category(
        'emergency',
        kind: CategoryKind.savings,
        sortOrder: 0,
      );
      final cats = [savings, wants, emergency];
      final allocs = [
        percent('savings', 3000),
        percent('wants', 2000),
        percent('emergency', 1000),
      ];
      // Unallocated: 1,400,000 - 420,000 - 280,000 - 140,000 = 560,000.

      test('the bonus goes to the first by sortOrder only', () {
        expect(
          target(
            periodBudget: budget(),
            cats: cats,
            allocs: allocs,
            forCategory: emergency,
          ),
          const Money(140000 + 560000),
        );
        expect(
          target(periodBudget: budget(), cats: cats, allocs: allocs),
          const Money(420000),
        );
      });

      test('list order does not matter, only sortOrder', () {
        expect(
          BudgetCalculator.bonusSavingsCategory([savings, emergency])?.id,
          'emergency',
        );
        expect(
          BudgetCalculator.bonusSavingsCategory([emergency, savings])?.id,
          'emergency',
        );
      });
    });

    test('no savings category means no bonus category', () {
      expect(BudgetCalculator.bonusSavingsCategory([wants]), isNull);
    });
  });
}
