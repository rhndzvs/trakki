import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/utils/date_only.dart';

void main() {
  group('today', () {
    test('is the local calendar day of the clock, with no time', () {
      final instant = DateTime.utc(2026, 11, 3, 1, 30);
      final local = instant.toLocal();

      final today = DateOnly.today(() => instant);

      expect(today, DateTime.utc(local.year, local.month, local.day));
      expect(today.isUtc, isTrue);
      expect(today.hour, 0);
    });

    test('midday UTC is the same day in every common time zone', () {
      expect(
        DateOnly.today(() => DateTime.utc(2026, 11, 20, 12)),
        DateTime.utc(2026, 11, 20),
      );
    });
  });
}
