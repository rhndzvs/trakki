import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_parser.dart';

void main() {
  test('parses whole amounts, decimals, and thousands separators', () {
    expect(MoneyParser.tryParse('1760'), const Money(176000));
    expect(MoneyParser.tryParse('1,760'), const Money(176000));
    expect(MoneyParser.tryParse('1760.5'), const Money(176050));
    expect(MoneyParser.tryParse('1,760.50'), const Money(176050));
    expect(MoneyParser.tryParse('0.01'), const Money(1));
    expect(MoneyParser.tryParse(' 700 '), const Money(70000));
    expect(MoneyParser.tryParse('700.'), const Money(70000));
    expect(MoneyParser.tryParse('0'), Money.zero);
  });

  test('is exact where floating point would drift', () {
    // 0.29 * 100 is 28.999999999999996 as a double.
    expect(MoneyParser.tryParse('0.29'), const Money(29));
    expect(MoneyParser.tryParse('1.15'), const Money(115));
  });

  test('rejects empty, negative, too many decimals, and junk', () {
    for (final text in ['', '  ', '-5', '1.234', 'abc', '1.2.3', '.5', '₱5']) {
      expect(MoneyParser.tryParse(text), isNull, reason: text);
    }
  });

  test('rejects amounts with more than 12 whole digits', () {
    expect(MoneyParser.tryParse('999999999999'), const Money(99999999999900));
    expect(MoneyParser.tryParse('1000000000000'), isNull);
  });
}
