import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/utils/percent_parser.dart';

void main() {
  group('tryParse', () {
    test('whole, one decimal, and two decimals', () {
      expect(PercentParser.tryParse('30'), 3000);
      expect(PercentParser.tryParse('30.5'), 3050);
      expect(PercentParser.tryParse('30.25'), 3025);
      expect(PercentParser.tryParse('0.01'), 1);
      expect(PercentParser.tryParse('30.'), 3000);
    });

    test('0 and 100 are the limits', () {
      expect(PercentParser.tryParse('0'), 0);
      expect(PercentParser.tryParse('100'), 10000);
      expect(PercentParser.tryParse('100.00'), 10000);
      expect(PercentParser.tryParse('100.01'), isNull);
      expect(PercentParser.tryParse('101'), isNull);
    });

    test('rejects empty, letters, negatives, and a third decimal', () {
      expect(PercentParser.tryParse(''), isNull);
      expect(PercentParser.tryParse('abc'), isNull);
      expect(PercentParser.tryParse('-5'), isNull);
      expect(PercentParser.tryParse('30.255'), isNull);
      expect(PercentParser.tryParse('.5'), isNull);
    });
  });

  test('format drops trailing zeros', () {
    expect(PercentParser.format(3000), '30');
    expect(PercentParser.format(3050), '30.5');
    expect(PercentParser.format(3025), '30.25');
    expect(PercentParser.format(1), '0.01');
    expect(PercentParser.format(10000), '100');
  });

  test('format and tryParse round-trip', () {
    for (final bp in [0, 1, 10, 99, 2050, 3333, 10000]) {
      expect(PercentParser.tryParse(PercentParser.format(bp)), bp);
    }
  });
}
