import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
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
}
