import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  final settings = BudgetSettings.defaults();

  MonthView month(
    int id,
    int year,
    int m, {
    int? rate = 50000,
    int days = 20,
    int onsite = 0,
    List<Entry> entries = const [],
  }) => buildMonthView(
    MonthRecord(
      id: id,
      year: year,
      month: m,
      inputs: MonthInputs(
        dailyRate: rate,
        internshipDays: days,
        onsiteDays: onsite,
        savingsPct: 30,
        wantsPct: 20,
        familyPct: 30,
      ),
    ),
    settings,
    entries,
  );

  Entry entry(BudgetCategory c, int amount) =>
      Entry(category: c, date: DateTime(2026, 11, 5), note: '', amount: amount);

  // Three months of the worked example (₱10,000 allowance each), with some
  // activity in the first two.
  final views = [
    month(
      1,
      2026,
      11,
      onsite: 9,
      entries: [
        entry(BudgetCategory.savings, 300000),
        entry(BudgetCategory.wants, 150000),
        entry(BudgetCategory.familySupport, 200000),
      ],
    ),
    month(
      2,
      2026,
      12,
      onsite: 4,
      entries: [
        entry(BudgetCategory.savings, 450000),
        entry(BudgetCategory.wants, 50000),
      ],
    ),
    month(3, 2027, 1),
  ];

  group('totals', () {
    final s = summarizeMonths(views);

    test('add up every month', () {
      expect(s.totalAllowance, 3000000); // 3 × ₱10,000
      expect(s.totalCommute, 198000 + 88000); // 9 and 4 onsite days
      expect(s.totalSavings, 750000);
      expect(s.totalWants, 200000);
      expect(s.totalFamily, 200000);
    });

    test('budget vs actual covers all four categories in order', () {
      expect(s.categories.map((c) => c.category), BudgetCategory.values);
      final commute = s.categories[0];
      expect(commute.budget, 3 * 176000);
      expect(commute.actual, 286000);
      final savings = s.categories[1];
      expect(savings.budget, 3 * 412000);
      expect(savings.actual, 750000);
    });
  });

  group('monthly series', () {
    final s = summarizeMonths(views);

    test('per-month expenses exclude savings', () {
      expect(s.months[0].expenses, 198000 + 150000 + 200000);
      expect(s.months[1].expenses, 88000 + 50000);
      expect(s.months[2].expenses, 0);
    });

    test('cumulative savings and goal run from the first month', () {
      expect(s.months.map((m) => m.cumulativeSavings), [
        300000,
        750000,
        750000,
      ]);
      expect(s.months.map((m) => m.cumulativeSavingsGoal), [
        412000,
        824000,
        1236000,
      ]);
    });

    test('months come out oldest first whatever the input order', () {
      final shuffled = summarizeMonths(views.reversed.toList());
      expect(shuffled.months.map((m) => m.month.month), [11, 12, 1]);
      expect(shuffled.months.last.cumulativeSavings, 750000);
    });
  });

  group('empty data', () {
    test('no months means zero totals and nothing to chart', () {
      final s = summarizeMonths(const []);
      expect(s.totalAllowance, 0);
      expect(s.months, isEmpty);
      expect(s.categories, hasLength(4));
      expect(s.hasAllowance, isFalse);
      expect(s.hasExpenses, isFalse);
      expect(s.hasSavingsProgress, isFalse);
      expect(s.hasBudgets, isFalse);
    });

    test('months without a daily rate have nothing to chart', () {
      final s = summarizeMonths([
        month(1, 2026, 11, rate: null),
        month(2, 2026, 12, rate: null),
      ]);
      expect(s.hasAllowance, isFalse);
      expect(s.hasExpenses, isFalse);
      expect(s.hasSavingsProgress, isFalse);
      expect(s.hasBudgets, isFalse);
    });

    test('a savings goal with nothing saved yet is still progress to show', () {
      final s = summarizeMonths([month(1, 2026, 11)]);
      expect(s.hasAllowance, isTrue);
      expect(s.hasExpenses, isFalse);
      expect(s.hasSavingsProgress, isTrue);
      expect(s.hasBudgets, isTrue);
    });
  });
}
