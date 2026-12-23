import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/calculators/greeting.dart';

void main() {
  const cases = [
    (0, 0, 'Good evening'),
    (4, 59, 'Good evening'),
    (5, 0, 'Good morning'),
    (11, 59, 'Good morning'),
    (12, 0, 'Good afternoon'),
    (17, 59, 'Good afternoon'),
    (18, 0, 'Good evening'),
    (23, 59, 'Good evening'),
  ];

  for (final (hour, minute, greeting) in cases) {
    final time = '$hour:${minute.toString().padLeft(2, '0')}';
    test('$time says "$greeting", with and without a name', () {
      final at = DateTime(2026, 11, 20, hour, minute);
      expect(Greeting.text(localTime: at), '$greeting!');
      expect(Greeting.text(localTime: at, name: 'Ana'), '$greeting, Ana!');
    });
  }
}
