import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

const base = MonthInputs(
  dailyRate: 50000,
  internshipDays: 20,
  onsiteDays: 0,
  savingsPct: 30,
  wantsPct: 20,
  familyPct: 30,
);

MonthHealth healthOf(MonthInputs inputs, {List<Entry> entries = const []}) =>
    monthHealthOf(
      inputs,
      calculateMonth(
        inputs: inputs,
        commuteRatePerDay: 22000,
        maxMonthlyCommuteBudget: 176000,
        entries: entries,
      ),
    );

Entry wants(int amount) => Entry(
  category: BudgetCategory.wants,
  date: DateTime(2026, 11, 5),
  note: '',
  amount: amount,
);

void main() {
  test('on track with no issues', () {
    expect(healthOf(base), MonthHealth.onTrack);
  });

  test('near limit above 90% of Wants', () {
    expect(healthOf(base, entries: [wants(150000)]), MonthHealth.nearLimit);
  });

  test('over budget for Wants or commute', () {
    expect(healthOf(base, entries: [wants(200000)]), MonthHealth.overBudget);
    expect(healthOf(base.copyWith(onsiteDays: 9)), MonthHealth.overBudget);
  });

  test('missing daily rate outranks spending warnings', () {
    final noRate = base.copyWith(dailyRate: () => null, onsiteDays: 3);
    expect(healthOf(noRate), MonthHealth.needsDailyRate);
  });

  test('over-allocation outranks everything', () {
    final bad = base.copyWith(
      dailyRate: () => null,
      savingsPct: 50,
      wantsPct: 30,
      familyPct: 30,
    );
    expect(healthOf(bad), MonthHealth.needsFixing);
  });
}
