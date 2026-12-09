import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  final settings = BudgetSettings.defaults();

  MonthRecord record(int year, int month, {int? rate = 50000}) => MonthRecord(
    id: 1,
    year: year,
    month: month,
    inputs: MonthInputs(
      dailyRate: rate,
      internshipDays: 20,
      onsiteDays: 0,
      savingsPct: 30,
      wantsPct: 20,
      familyPct: 30,
    ),
  );

  test('a month inside the internship is clipped and calculated', () {
    final view = buildMonthView(record(2026, 11), settings, const []);
    expect(view.insideInternship, isTrue);
    expect(view.span.start, DateTime.utc(2026, 11, 3));
    expect(view.budget.monthlyAllowance, 1000000);
    expect(view.health, MonthHealth.onTrack);
  });

  test('a month left outside the internship is flagged', () {
    final view = buildMonthView(record(2027, 6), settings, const []);
    expect(view.insideInternship, isFalse);
    expect(view.span.start, DateTime.utc(2027, 6, 1));
  });

  test('health reflects the inputs', () {
    final view = buildMonthView(
      record(2026, 12, rate: null),
      settings,
      const [],
    );
    expect(view.health, MonthHealth.needsDailyRate);
  });
}
