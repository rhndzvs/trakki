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
    bool isOver(List<Allocation> allocations, Money totalIncome) =>
        BudgetCalculator.isOverAllocated('2026-11', allocations, totalIncome);

    Money overBy(List<Allocation> allocations, Money totalIncome) =>
        BudgetCalculator.overAllocatedBy('2026-11', allocations, totalIncome);

    test('no allocations: everything is unallocated', () {
      final allocated = BudgetCalculator.totalAllocated('2026-11', [], income);
      final left = BudgetCalculator.unallocated(income, allocated);
      expect(allocated, Money.zero);
      expect(left, income);
      expect(isOver([], income), isFalse);
      expect(overBy([], income), Money.zero);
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
      expect(isOver(allocations, income), isTrue);
      expect(overBy(allocations, income), const Money(140000));
    });

    test('a fixed allocation larger than income is over-allocated', () {
      final allocations = [fixed('rent', 1500000)];
      expect(isOver(allocations, income), isTrue);
      expect(overBy(allocations, income), const Money(100000));
    });

    test('exactly 100% is not over-allocated', () {
      final allocations = [percent('a', 10000)];
      final allocated = BudgetCalculator.totalAllocated(
        '2026-11',
        allocations,
        income,
      );
      expect(BudgetCalculator.unallocated(income, allocated), Money.zero);
      expect(isOver(allocations, income), isFalse);
    });

    test('zero income with fixed allocations is over-allocated', () {
      final allocations = [fixed('c', 176000), percent('s', 3000)];
      final allocated = BudgetCalculator.totalAllocated(
        '2026-11',
        allocations,
        Money.zero,
      );
      expect(allocated, const Money(176000));
      expect(isOver(allocations, Money.zero), isTrue);
      expect(overBy(allocations, Money.zero), const Money(176000));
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

    test('rounding drift over income is not over-allocation', () {
      // 50% of 1 centavo rounds up to 1, twice: the rounded total is 2.
      const oneCentavo = Money(1);
      final allocations = [percent('a', 5000), percent('b', 5000)];
      final allocated = BudgetCalculator.totalAllocated(
        '2026-11',
        allocations,
        oneCentavo,
      );
      final raw = BudgetCalculator.unallocated(oneCentavo, allocated);
      expect(allocated, const Money(2));
      expect(raw, const Money(-1));
      // The exact plan is 100% of income, so it is valid.
      expect(isOver(allocations, oneCentavo), isFalse);
      expect(overBy(allocations, oneCentavo), Money.zero);
      // And the drift is never shown as negative money.
      expect(
        BudgetCalculator.displayUnallocated(raw, isOverAllocated: false),
        Money.zero,
      );
    });

    test('displayUnallocated keeps a real shortfall when over', () {
      expect(
        BudgetCalculator.displayUnallocated(
          const Money(-500),
          isOverAllocated: true,
        ),
        const Money(-500),
      );
      expect(
        BudgetCalculator.displayUnallocated(
          const Money(700),
          isOverAllocated: false,
        ),
        const Money(700),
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

  group('exact over-allocation', () {
    bool isOver(List<Allocation> allocations, int incomeMinor) =>
        BudgetCalculator.isOverAllocated(
          '2026-11',
          allocations,
          Money(incomeMinor),
        );

    Money overBy(List<Allocation> allocations, int incomeMinor) =>
        BudgetCalculator.overAllocatedBy(
          '2026-11',
          allocations,
          Money(incomeMinor),
        );

    test('1 centavo split 50/50 is not over-allocated', () {
      expect(isOver([percent('a', 5000), percent('b', 5000)], 1), isFalse);
    });

    final validPlans = <String, List<int>>{
      '50/50': [5000, 5000],
      '33.33/33.33/33.34': [3333, 3333, 3334],
      '33.33 × 3 (99.99%)': [3333, 3333, 3333],
    };

    validPlans.forEach((name, basisPoints) {
      test('$name is never flagged for any income 0 to 2000 centavos', () {
        final allocations = [
          for (var i = 0; i < basisPoints.length; i++)
            percent('c$i', basisPoints[i]),
        ];
        for (var incomeMinor = 0; incomeMinor <= 2000; incomeMinor++) {
          final income = Money(incomeMinor);
          final raw = BudgetCalculator.unallocated(
            income,
            BudgetCalculator.totalAllocated('2026-11', allocations, income),
          );
          final over = isOver(allocations, incomeMinor);
          expect(over, isFalse, reason: 'income $incomeMinor');
          expect(
            overBy(allocations, incomeMinor),
            Money.zero,
            reason: 'income $incomeMinor',
          );
          expect(
            BudgetCalculator.displayUnallocated(raw, isOverAllocated: over),
            isNot(lessThan(Money.zero)),
            reason: 'income $incomeMinor',
          );
        }
      });
    });

    test('100.01% on a large income is flagged with the exact excess', () {
      // ₱1,000,000,000.00 × 0.01% = ₱100,000.00
      const billionPesos = 100000000000;
      final allocations = [percent('a', 10001)];
      expect(isOver(allocations, billionPesos), isTrue);
      expect(overBy(allocations, billionPesos), const Money(10000000));
    });

    test('100.01% of 1 centavo is flagged, rounded up to 1 centavo', () {
      final allocations = [percent('a', 10001)];
      expect(isOver(allocations, 1), isTrue);
      expect(overBy(allocations, 1), const Money(1));
    });

    test('a fixed amount larger than income: exact difference', () {
      final allocations = [fixed('rent', 1400001)];
      expect(isOver(allocations, 1400000), isTrue);
      expect(overBy(allocations, 1400000), const Money(1));
    });

    test('a fixed amount equal to income is not over', () {
      expect(isOver([fixed('rent', 1400000)], 1400000), isFalse);
    });

    test('fixed plus percent: exact sum is compared, excess rounded up', () {
      // 100 + 70% of 333 = 100 + 233.1 = 333.1 > 333.
      final allocations = [fixed('f', 100), percent('p', 7000)];
      expect(isOver(allocations, 333), isTrue);
      expect(overBy(allocations, 333), const Money(1));
      // 100 + 70% of 334 = 333.8 <= 334.
      expect(isOver(allocations, 334), isFalse);
    });

    test('Intern plan with 10 workdays is over by the exact amount', () {
      // 176,000 + 80% of 700,000 = 736,000, over by 36,000.
      final allocations = [
        fixed('commute', 176000),
        percent('savings', 3000),
        percent('wants', 2000),
        percent('family', 3000),
      ];
      expect(isOver(allocations, 700000), isTrue);
      expect(overBy(allocations, 700000), const Money(36000));
    });

    test('allocations from other periods are ignored', () {
      final allocations = [
        percent('a', 10000),
        percent('a', 9000, periodKey: '2026-12'),
      ];
      expect(isOver(allocations, 1400000), isFalse);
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
