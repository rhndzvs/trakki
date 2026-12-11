import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

void main() {
  group('parseMoney', () {
    test('accepts plain, formatted and decimal amounts as centavos', () {
      expect(parseMoney('220').value, 22000);
      expect(parseMoney('₱1,760.00').value, 176000);
      expect(parseMoney(' 1760.5 ').value, 176050);
      expect(parseMoney('0.05').value, 5);
      expect(parseMoney('0').value, 0);
    });

    test('rejects empty, non-numeric, negative and over-precise input', () {
      expect(parseMoney('').error, InputError.empty);
      expect(parseMoney('abc').error, InputError.notANumber);
      expect(parseMoney('12a').error, InputError.notANumber);
      expect(parseMoney('1.2.3').error, InputError.notANumber);
      expect(parseMoney('-5').error, InputError.negative);
      // Anything starting with a minus says why, even before it is a number.
      expect(parseMoney('-').error, InputError.negative);
      expect(parseMoney('-abc').error, InputError.negative);
      expect(parseMoney('5-').error, InputError.notANumber);
      expect(parseMoney('1.234').error, InputError.tooManyDecimals);
    });
  });

  group('parsePercent', () {
    test('accepts 0 to 100, with an optional % sign', () {
      expect(parsePercent('0').value, 0);
      expect(parsePercent('30').value, 30);
      expect(parsePercent('12.5%').value, 12.5);
      expect(parsePercent('100').value, 100);
    });

    test('rejects values outside 0 to 100 and bad input', () {
      expect(parsePercent('100.01').error, InputError.outOfRange);
      expect(parsePercent('-1').error, InputError.negative);
      expect(parsePercent('ten').error, InputError.notANumber);
      expect(parsePercent('').error, InputError.empty);
      expect(parsePercent('1.234').error, InputError.tooManyDecimals);
    });
  });

  group('parseDays', () {
    test('accepts whole numbers up to the limit', () {
      expect(parseDays('9').value, 9);
      expect(parseDays('0').value, 0);
      expect(parseDays('31', max: 31).value, 31);
    });

    test('rejects fractions, negatives, text and values over the limit', () {
      expect(parseDays('2.5').error, InputError.tooManyDecimals);
      expect(parseDays('-1').error, InputError.negative);
      expect(parseDays('x').error, InputError.notANumber);
      expect(parseDays('32', max: 31).error, InputError.outOfRange);
    });
  });

  group('parseEntryAmount', () {
    test('accepts amounts above zero', () {
      expect(parseEntryAmount('150.25').value, 15025);
      expect(parseEntryAmount('0.01').value, 1);
    });

    test('rejects zero and anything parseMoney rejects', () {
      expect(parseEntryAmount('0').error, InputError.zero);
      expect(parseEntryAmount('0.00').error, InputError.zero);
      expect(parseEntryAmount('-5').error, InputError.negative);
      expect(parseEntryAmount('').error, InputError.empty);
    });
  });
}
