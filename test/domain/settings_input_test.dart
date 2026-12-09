import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  SettingsInput input({
    DateTime? start,
    DateTime? end,
    String dailyRate = '',
    String commuteRate = '220',
    String maxCommute = '1760',
    String savings = '30',
    String wants = '20',
    String family = '30',
  }) => SettingsInput(
    start: start ?? DateTime.utc(2026, 11, 3),
    end: end ?? DateTime.utc(2027, 5, 3),
    dailyRate: dailyRate,
    commuteRate: commuteRate,
    maxCommute: maxCommute,
    savings: savings,
    wants: wants,
    family: family,
  );

  test('the defaults as typed make the default settings', () {
    final s = input().toSettings()!;
    final d = BudgetSettings.defaults();
    expect(s.internshipStart, d.internshipStart);
    expect(s.internshipEnd, d.internshipEnd);
    expect(s.commuteRatePerDay, 22000);
    expect(s.maxMonthlyCommuteBudget, 176000);
    expect(s.defaultDailyRate, isNull);
    expect(
      [s.defaultSavingsPct, s.defaultWantsPct, s.defaultFamilyPct],
      [30, 20, 30],
    );
  });

  test('money is parsed to centavos and percentages keep 2 decimals', () {
    final s = input(
      dailyRate: '₱1,500.50',
      commuteRate: '250',
      wants: '12.25',
    ).toSettings()!;
    expect(s.defaultDailyRate, 150050);
    expect(s.commuteRatePerDay, 25000);
    expect(s.defaultWantsPct, 12.25);
  });

  group('dates', () {
    test('a one-day internship is fine', () {
      final day = DateTime.utc(2026, 11, 3);
      expect(input(start: day, end: day).datesOk, isTrue);
    });

    test('end before start is rejected', () {
      final i = input(
        start: DateTime.utc(2027, 1, 1),
        end: DateTime.utc(2026, 12, 31),
      );
      expect(i.datesOk, isFalse);
      expect(i.toSettings(), isNull);
    });
  });

  group('daily rate', () {
    test('empty means not set yet', () {
      expect(input(dailyRate: '  ').dailyRateOk, isTrue);
      expect(SettingsInput.parseOptionalMoney('').value, isNull);
    });

    test('negative or non-numeric is rejected', () {
      for (final bad in ['-5', 'abc', '1.234']) {
        expect(input(dailyRate: bad).dailyRateOk, isFalse, reason: bad);
        expect(input(dailyRate: bad).toSettings(), isNull, reason: bad);
      }
    });
  });

  group('commute', () {
    test('both amounts are required', () {
      expect(input(commuteRate: '').commuteOk, isFalse);
      expect(input(maxCommute: '').commuteOk, isFalse);
      expect(input(commuteRate: '-1').commuteOk, isFalse);
      expect(input(commuteRate: '0', maxCommute: '0').commuteOk, isTrue);
    });
  });

  group('split', () {
    test('50/30/30 is over-allocated (worked example)', () {
      final i = input(savings: '50', wants: '30', family: '30');
      expect(i.splitOk, isFalse);
      expect(i.toSettings(), isNull);
    });

    test('exactly 100% is fine, and so is less', () {
      expect(input(savings: '50', wants: '20', family: '30').splitOk, isTrue);
      expect(input(savings: '0', wants: '0', family: '0').splitOk, isTrue);
    });

    test('each percentage must be 0 to 100 with at most 2 decimals', () {
      expect(input(savings: '101').splitOk, isFalse);
      expect(input(wants: '-1').splitOk, isFalse);
      expect(input(family: '').splitOk, isFalse);
      expect(input(family: '10.125').splitOk, isFalse);
    });
  });
}
