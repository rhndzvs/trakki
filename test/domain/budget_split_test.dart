import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  MonthBudget month({
    int? rate = 50000,
    int days = 20,
    double savings = 30,
    double wants = 20,
    double family = 30,
  }) => calculateMonth(
    inputs: MonthInputs(
      dailyRate: rate,
      internshipDays: days,
      onsiteDays: 0,
      savingsPct: savings,
      wantsPct: wants,
      familyPct: family,
    ),
    commuteRatePerDay: 22000,
    maxMonthlyCommuteBudget: 176000,
  );

  Map<BudgetCategory, (int, int)> byCategory(BudgetSplit s) => {
    for (final slice in s.slices)
      slice.category: (slice.amount, slice.shareBasisPoints),
  };

  test('worked example: the four budgets make up the whole allowance', () {
    final split = budgetSplitOf(month());
    expect(split.allowance, 1000000);
    expect(byCategory(split), {
      BudgetCategory.commute: (176000, 1760),
      // 2,472 base + 1,648 unallocated.
      BudgetCategory.savings: (412000, 4120),
      BudgetCategory.wants: (164800, 1648),
      BudgetCategory.familySupport: (247200, 2472),
    });
    expect(split.slices.fold(0, (s, x) => s + x.amount), split.allowance);
    expect(split.canDraw, isTrue);
  });

  test('slices are always in category order, all four', () {
    final split = budgetSplitOf(month());
    expect(split.slices.map((s) => s.category), BudgetCategory.values);
  });

  test('shares that do not divide evenly still add up to exactly 100%', () {
    for (final rate in [33300, 70001, 123457]) {
      for (final days in [1, 3, 7, 21]) {
        final split = budgetSplitOf(
          month(
            rate: rate,
            days: days,
            savings: 33.33,
            wants: 33.33,
            family: 0,
          ),
        );
        final total = split.slices.fold(0, (s, x) => s + x.shareBasisPoints);
        expect(total, 10000, reason: 'rate $rate × $days days');
      }
    }
  });

  test('a small allowance is all commute (rate 50 × 10 days)', () {
    final split = budgetSplitOf(month(rate: 5000, days: 10));
    expect(byCategory(split)[BudgetCategory.commute], (50000, 10000));
    expect(byCategory(split)[BudgetCategory.savings], (0, 0));
  });

  test('no daily rate: empty, nothing to draw', () {
    final split = budgetSplitOf(month(rate: null));
    expect(split.isEmpty, isTrue);
    expect(split.canDraw, isFalse);
    expect(split.slices.every((s) => s.shareBasisPoints == 0), isTrue);
  });

  test('50/30/30 is over-allocated and is not drawn', () {
    final split = budgetSplitOf(month(savings: 50, wants: 30, family: 30));
    expect(split.isOverAllocated, isTrue);
    expect(split.overAllocatedBasisPoints, 11000);
    expect(split.canDraw, isFalse);
  });

  test('over-allocated is flagged even before there is an allowance', () {
    final split = budgetSplitOf(
      month(rate: null, savings: 50, wants: 30, family: 30),
    );
    expect(split.isOverAllocated, isTrue);
  });
}
