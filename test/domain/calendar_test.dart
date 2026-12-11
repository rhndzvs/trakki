import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

void main() {
  group('countWeekdays', () {
    test('counts Monday to Friday, both ends inclusive', () {
      // Mon Nov 2 to Sun Nov 8, 2026.
      expect(countWeekdays(DateTime(2026, 11, 2), DateTime(2026, 11, 8)), 5);
    });

    test('single weekday and single weekend day', () {
      expect(countWeekdays(DateTime(2027, 5, 3), DateTime(2027, 5, 3)), 1);
      expect(countWeekdays(DateTime(2027, 5, 1), DateTime(2027, 5, 1)), 0);
    });

    test('end before start gives 0', () {
      expect(countWeekdays(DateTime(2026, 11, 5), DateTime(2026, 11, 3)), 0);
    });

    test('ignores the time of day', () {
      expect(
        countWeekdays(
          DateTime(2026, 11, 2, 23, 59),
          DateTime(2026, 11, 3, 0, 1),
        ),
        2,
      );
    });
  });
}
