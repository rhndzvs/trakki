import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

/// The worked example from CLAUDE.md, in centavos: ₱500 × 20 days.
const example = MonthInputs(
  dailyRate: 50000,
  internshipDays: 20,
  onsiteDays: 8,
  savingsPct: 30,
  wantsPct: 20,
  familyPct: 30,
);

MonthBudget calc(MonthInputs inputs, {List<Entry> entries = const []}) =>
    calculateMonth(
      inputs: inputs,
      commuteRatePerDay: BudgetSettings.defaultCommuteRatePerDay,
      maxMonthlyCommuteBudget: BudgetSettings.defaultMaxMonthlyCommuteBudget,
      entries: entries,
    );

Entry entry(BudgetCategory c, int amount) => Entry(
  category: c,
  date: DateTime(2026, 11, 5),
  note: 'test',
  amount: amount,
);

void main() {
  group('worked example (₱500 × 20 days, 30/20/30)', () {
    final b = calc(example);

    test('allowance, commute budget and distributable', () {
      expect(b.monthlyAllowance, 1000000); // ₱10,000
      expect(b.commuteBudget, 176000); // ₱1,760
      expect(b.distributable, 824000); // ₱8,240
    });

    test('percentage budgets and unallocated', () {
      expect(b.savingsBase, 247200); // ₱2,472
      expect(b[BudgetCategory.wants].budget, 164800); // ₱1,648
      expect(b[BudgetCategory.familySupport].budget, 247200); // ₱2,472
      expect(b.unallocated, 164800); // ₱1,648
    });

    test('leftover goes to savings', () {
      expect(b[BudgetCategory.savings].budget, 412000); // ₱4,120
    });

    test('8 onsite days fit the commute budget exactly, no issues', () {
      expect(b[BudgetCategory.commute].actual, 176000);
      expect(b[BudgetCategory.commute].status, BudgetStatus.onTrack);
      expect(b.issues, isEmpty);
    });
  });

  group('commute', () {
    test('9 onsite days cost ₱1,980 and fire the commute warning', () {
      final b = calc(example.copyWith(onsiteDays: 9));
      expect(b[BudgetCategory.commute].actual, 198000);
      expect(b[BudgetCategory.commute].status, BudgetStatus.overBudget);
      expect(b[BudgetCategory.commute].remaining, -22000);
      expect(b.issues, [
        const BudgetIssue(
          IssueType.commuteOverBudget,
          category: BudgetCategory.commute,
          amount: 22000,
        ),
      ]);
      expect(b.issues.single.severity, IssueSeverity.warning);
    });

    test('commute budget is capped at the allowance (₱50 × 10 days)', () {
      final b = calc(
        example.copyWith(dailyRate: () => 5000, internshipDays: 10),
      );
      expect(b.monthlyAllowance, 50000);
      expect(b.commuteBudget, 50000);
      expect(b.distributable, 0);
      expect(b[BudgetCategory.savings].budget, 0);
      expect(b[BudgetCategory.wants].budget, 0);
      expect(b[BudgetCategory.familySupport].budget, 0);
    });

    test('commute is never near-limit, only on track or over', () {
      final b = calc(example.copyWith(onsiteDays: 8));
      expect(b[BudgetCategory.commute].actual, b.commuteBudget);
      expect(b[BudgetCategory.commute].status, BudgetStatus.onTrack);
    });
  });

  group('over-allocation', () {
    test('50/30/30 is an error and nothing extra goes to savings', () {
      final b = calc(
        example.copyWith(savingsPct: 50, wantsPct: 30, familyPct: 30),
      );
      expect(b.hasErrors, isTrue);
      expect(
        b.issues,
        contains(const BudgetIssue(IssueType.overAllocated, amount: 11000)),
      );
      expect(b.issues.first.severity, IssueSeverity.error);
      expect(b.unallocated, -82400);
      expect(b[BudgetCategory.savings].budget, b.savingsBase);
    });

    test('exactly 100% is allowed', () {
      final b = calc(
        example.copyWith(savingsPct: 50, wantsPct: 20, familyPct: 30),
      );
      expect(b.hasErrors, isFalse);
      expect(b.unallocated, 0);
    });

    test('decimal percentages adding to 100 are not flagged', () {
      final b = calc(
        example.copyWith(savingsPct: 33.3, wantsPct: 33.3, familyPct: 33.4),
      );
      expect(b.hasErrors, isFalse);
    });
  });

  group('rounding', () {
    test('splits round down and the remainder goes to savings', () {
      // ₱100.01 distributable after commute, split 33.33 / 33.33 / 33.34.
      final b = calc(
        const MonthInputs(
          dailyRate: 186001,
          internshipDays: 1,
          onsiteDays: 0,
          savingsPct: 33.33,
          wantsPct: 33.33,
          familyPct: 33.34,
        ),
      );
      expect(b.distributable, 10001);
      expect(b.savingsBase, 3333);
      expect(b[BudgetCategory.wants].budget, 3333);
      expect(b[BudgetCategory.familySupport].budget, 3334);
      expect(b.unallocated, 1);
      expect(b[BudgetCategory.savings].budget, 3334);
      final total =
          b[BudgetCategory.savings].budget +
          b[BudgetCategory.wants].budget +
          b[BudgetCategory.familySupport].budget;
      expect(total, b.distributable);
    });
  });

  group('actuals from entries', () {
    test('each category sums only its own entries', () {
      final b = calc(
        example,
        entries: [
          entry(BudgetCategory.wants, 50000),
          entry(BudgetCategory.wants, 25050),
          entry(BudgetCategory.familySupport, 100000),
          entry(BudgetCategory.savings, 200000),
        ],
      );
      expect(b[BudgetCategory.wants].actual, 75050);
      expect(b[BudgetCategory.familySupport].actual, 100000);
      expect(b[BudgetCategory.savings].actual, 200000);
      expect(b[BudgetCategory.wants].remaining, 164800 - 75050);
    });

    test('no entries means zero actuals', () {
      final b = calc(example);
      for (final c in BudgetCategory.itemized) {
        expect(b[c].actual, 0);
      }
    });
  });

  group('wants and family status (budget ₱1,648 for wants)', () {
    BudgetStatus wantsStatus(int actual) => calc(
      example,
      entries: [entry(BudgetCategory.wants, actual)],
    )[BudgetCategory.wants].status;

    test('at exactly 90% is on track', () {
      expect(wantsStatus(148320), BudgetStatus.onTrack);
    });

    test('above 90% is near limit (amber warning)', () {
      expect(wantsStatus(148321), BudgetStatus.nearLimit);
      expect(wantsStatus(164800), BudgetStatus.nearLimit);
      final b = calc(example, entries: [entry(BudgetCategory.wants, 150000)]);
      expect(b.issues, [
        const BudgetIssue(IssueType.nearLimit, category: BudgetCategory.wants),
      ]);
    });

    test('above budget is over budget (red warning) with the amount over', () {
      expect(wantsStatus(164801), BudgetStatus.overBudget);
      final b = calc(
        example,
        entries: [entry(BudgetCategory.familySupport, 279200)],
      );
      expect(b[BudgetCategory.familySupport].status, BudgetStatus.overBudget);
      expect(b.issues, [
        const BudgetIssue(
          IssueType.overBudget,
          category: BudgetCategory.familySupport,
          amount: 32000,
        ),
      ]);
    });

    test('zero budget with zero spending is on track', () {
      final b = calc(example.copyWith(wantsPct: 0));
      expect(b[BudgetCategory.wants].status, BudgetStatus.onTrack);
    });
  });

  group('savings is a goal', () {
    test('reaching or passing the goal is good, with no warning', () {
      final b = calc(example, entries: [entry(BudgetCategory.savings, 500000)]);
      expect(b[BudgetCategory.savings].status, BudgetStatus.goalReached);
      expect(b.issues, isEmpty);
    });

    test('falling short is neutral, with no warning', () {
      final b = calc(example, entries: [entry(BudgetCategory.savings, 1000)]);
      expect(b[BudgetCategory.savings].status, BudgetStatus.belowGoal);
      expect(b.issues, isEmpty);
    });
  });

  group('daily rate not set yet', () {
    test('everything is zero and there are no errors', () {
      final b = calc(example.copyWith(dailyRate: () => null, onsiteDays: 0));
      expect(b.monthlyAllowance, 0);
      expect(b.commuteBudget, 0);
      expect(b.distributable, 0);
      expect(b.issues, isEmpty);
    });
  });

  group('left to spend (Wants + Family Support budgets minus spending)', () {
    test('worked example with nothing spent: 1,648 + 2,472', () {
      expect(calc(example).leftToSpend, 412000); // ₱4,120
    });

    test('savings and commute never count as spendable', () {
      final b = calc(
        example.copyWith(onsiteDays: 9),
        entries: [entry(BudgetCategory.savings, 300000)],
      );
      expect(b.leftToSpend, 412000);
    });

    test('goes down with Wants and Family spending', () {
      final b = calc(
        example,
        entries: [
          entry(BudgetCategory.wants, 100000),
          entry(BudgetCategory.familySupport, 50000),
        ],
      );
      expect(b.leftToSpend, 412000 - 150000);
    });

    test('is negative when spending is over both budgets in total', () {
      final b = calc(
        example,
        entries: [
          entry(BudgetCategory.wants, 164800),
          entry(BudgetCategory.familySupport, 300000),
        ],
      );
      expect(b.leftToSpend, 247200 - 300000); // ₱528 over
    });

    test('is zero without a daily rate', () {
      expect(calc(example.copyWith(dailyRate: () => null)).leftToSpend, 0);
    });
  });
}
