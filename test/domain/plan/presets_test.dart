import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  final today = DateTime(2026, 12, 11);

  group('addMonths', () {
    test('keeps the day, or the last day of a shorter month', () {
      expect(addMonths(DateTime(2026, 11, 3), 6), DateTime.utc(2027, 5, 3));
      expect(addMonths(DateTime(2026, 8, 31), 6), DateTime.utc(2027, 2, 28));
      expect(addMonths(DateTime(2027, 8, 31), 6), DateTime.utc(2028, 2, 29));
    });
  });

  group('Intern', () {
    final d = presetDraft(PlanPreset.intern, today);

    test('starts today and ends six months later, on daily rate', () {
      expect(d.startDate, DateTime.utc(2026, 12, 11));
      expect(d.endDate, DateTime.utc(2027, 6, 11));
      expect(d.incomeMode, IncomeMode.dailyRate);
      expect(d.defaultDailyRate, isNull);
    });

    test('has the original four categories, valid as they are', () {
      expect(d.categories.map((c) => c.name), [
        'Commute',
        'Savings',
        'Wants',
        'Family Support',
      ]);
      expect(
        d.categories.first.toRule(),
        const PerDayRule(ratePerDay: 22000, monthlyCap: 176000),
      );
      expect(d.categories.map((c) => c.defaultPct), [null, 3000, 2000, 3000]);
      expect(d.isValid, isTrue);
    });
  });

  test('Student: fixed income, Transport needs a rate and cap', () {
    final d = presetDraft(PlanPreset.student, today);
    expect(d.incomeMode, IncomeMode.fixedMonthly);
    expect(d.endDate, isNull);
    expect(d.categories.map((c) => c.name), [
      'Transport',
      'Food',
      'School',
      'Wants',
      'Savings',
    ]);
    expect(d.categoryProblems, {
      0: [CategoryProblem.rateMissing, CategoryProblem.capMissing],
    });
  });

  test('Employee: rent needs an amount, commute a rate and cap', () {
    final d = presetDraft(PlanPreset.employee, today);
    expect(d.categories.map((c) => c.name), [
      'Rent & Bills',
      'Commute',
      'Food',
      'Family',
      'Wants',
      'Savings',
    ]);
    expect(d.categoryProblems.keys, [0, 1]);
    expect(d.categoryProblems[0], [CategoryProblem.amountMissing]);
  });

  test('Custom: Savings 20% and Spending 80%', () {
    final d = presetDraft(PlanPreset.custom, today);
    expect(d.categories.map((c) => (c.name, c.defaultPct)), [
      ('Savings', 2000),
      ('Spending', 8000),
    ]);
    expect(d.isValid, isTrue);
  });

  for (final preset in PlanPreset.values) {
    test(
      '${preset.name}: percentages within 100%, unique colors, one savings',
      () {
        final d = presetDraft(preset, today);
        final total = d.categories.fold(0, (s, c) => s + (c.defaultPct ?? 0));
        expect(total, lessThanOrEqualTo(fullPercent));
        expect(d.listProblems, isEmpty);
        expect(d.defaultMonthlyIncome, isNull);
        expect(completeDraft(preset, today: today).isValid, isTrue);
      },
    );
  }
}
