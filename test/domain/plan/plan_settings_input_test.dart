import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

/// The Intern form as setup fills it in: Commute rate and cap, then the
/// three percentages, keyed by category index.
PlanSettingsInput internInput({
  String dailyRate = '500',
  String rate = '220',
  String cap = '1,760',
  List<String> pcts = const ['30', '20', '30'],
  DateTime? end,
}) => PlanSettingsInput(
  start: DateTime.utc(2026, 11, 3),
  end: end ?? DateTime.utc(2027, 5, 3),
  dailyRate: dailyRate,
  categories: internCategories,
  rates: {0: rate},
  caps: {0: cap},
  percents: {1: pcts[0], 2: pcts[1], 3: pcts[2]},
);

void main() {
  test('valid Intern input gives the Intern categories', () {
    final input = internInput();
    expect(input.isValid, isTrue);
    expect(input.dailyRateValue, 50000);
    expect(input.percentTotal, 8000);
    final drafts = input.toCategories()!;
    expect(drafts.map((d) => d.toRule()), [
      const PerDayRule(ratePerDay: 22000, monthlyCap: 176000),
      const SavingsRule(defaultPct: 3000),
      const PercentRule(defaultPct: 2000),
      const PercentRule(defaultPct: 3000),
    ]);
  });

  test('a start date in the past is fine; end before start is not', () {
    expect(internInput().datesOk, isTrue);
    expect(internInput(end: DateTime.utc(2026, 11, 2)).datesOk, isFalse);
  });

  test('the daily rate is optional but must parse', () {
    expect(internInput(dailyRate: ' ').dailyRateOk, isTrue);
    expect(internInput(dailyRate: ' ').dailyRateValue, isNull);
    expect(internInput(dailyRate: '-5').dailyRateOk, isFalse);
  });

  test('per-day rate and cap are required', () {
    expect(internInput(rate: '').perDayOk, isFalse);
    expect(internInput(cap: 'abc').perDayOk, isFalse);
    expect(internInput(rate: '').toCategories(), isNull);
  });

  test('percentages: each 0 to 100 and 100% or less together', () {
    expect(internInput(pcts: ['50', '30', '30']).splitOk, isFalse);
    expect(internInput(pcts: ['50', '30', '30']).percentTotal, 11000);
    expect(internInput(pcts: ['12.5', '20', '30']).percentTotal, 6250);
    expect(internInput(pcts: ['', '20', '30']).percentTotal, isNull);
    expect(internInput(pcts: ['101', '0', '0']).splitOk, isFalse);
  });

  test('parsePercentHundredths stores exact hundredths', () {
    expect(parsePercentHundredths('33.33').value, 3333);
    expect(parsePercentHundredths('30%').value, 3000);
    expect(parsePercentHundredths('-1').error, InputError.negative);
  });
}
