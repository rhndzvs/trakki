import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/converters/date_only_converter.dart';

void main() {
  group('DateOnlyConverter', () {
    const c = DateOnlyConverter();

    test('round-trips as yyyy-MM-dd with no time zone shift', () {
      expect(c.toSql(DateTime(2027, 5, 3, 23, 30)), '2027-05-03');
      expect(c.fromSql('2027-05-03'), DateTime.utc(2027, 5, 3));
    });
  });
}
