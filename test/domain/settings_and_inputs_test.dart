import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  group('BudgetSettings.defaults', () {
    final s = BudgetSettings.defaults();

    test('match CLAUDE.md', () {
      expect(s.internshipStart, DateTime.utc(2026, 11, 3));
      expect(s.internshipEnd, DateTime.utc(2027, 5, 3));
      expect(s.commuteRatePerDay, 22000);
      expect(s.maxMonthlyCommuteBudget, 176000);
      expect(s.defaultDailyRate, isNull);
      expect(s.defaultSavingsPct, 30);
      expect(s.defaultWantsPct, 20);
      expect(s.defaultFamilyPct, 30);
    });

    test('are valid', () {
      expect(s.validate(), isEmpty);
    });
  });

  group('BudgetSettings.validate', () {
    final s = BudgetSettings.defaults();

    test('end before start', () {
      expect(s.copyWith(internshipEnd: DateTime(2026, 1, 1)).validate(), [
        SettingsError.endBeforeStart,
      ]);
    });

    test('negative amounts', () {
      expect(s.copyWith(commuteRatePerDay: -1).validate(), [
        SettingsError.negativeAmount,
      ]);
      expect(s.copyWith(defaultDailyRate: () => -100).validate(), [
        SettingsError.negativeAmount,
      ]);
    });

    test('percent out of range', () {
      expect(s.copyWith(defaultWantsPct: -5).validate(), [
        SettingsError.percentOutOfRange,
      ]);
    });

    test('default percentages over 100', () {
      expect(s.copyWith(defaultSavingsPct: 60).validate(), [
        SettingsError.overAllocated,
      ]);
    });

    test('copyWith can clear the default daily rate', () {
      final withRate = s.copyWith(defaultDailyRate: () => 50000);
      expect(withRate.defaultDailyRate, 50000);
      expect(
        withRate.copyWith(defaultDailyRate: () => null).defaultDailyRate,
        isNull,
      );
    });
  });

  group('MonthInputs.defaultsFor', () {
    test('uses settings defaults and the weekday count', () {
      final settings = BudgetSettings.defaults().copyWith(
        defaultDailyRate: () => 50000,
      );
      final nov = generateMonths(
        settings.internshipStart,
        settings.internshipEnd,
      ).first;
      final inputs = MonthInputs.defaultsFor(nov, settings);
      expect(
        inputs,
        const MonthInputs(
          dailyRate: 50000,
          internshipDays: 20,
          onsiteDays: 0,
          savingsPct: 30,
          wantsPct: 20,
          familyPct: 30,
        ),
      );
    });
  });

  test('percentOf rounds down to a whole centavo', () {
    expect(percentOf(824000, 30), 247200);
    expect(percentOf(10001, 33.33), 3333);
    expect(percentOf(999, 12.5), 124); // 124.875
    expect(percentOf(0, 50), 0);
  });

  test('Entry cannot be commute', () {
    expect(
      () => Entry(
        category: BudgetCategory.commute,
        date: DateTime(2026),
        note: '',
        amount: 1,
      ),
      throwsA(isA<AssertionError>()),
    );
  });

  test('category labels match DESIGN.md', () {
    expect(BudgetCategory.values.map((c) => c.label), [
      'Commute',
      'Savings',
      'Wants',
      'Family Support',
    ]);
  });
}
