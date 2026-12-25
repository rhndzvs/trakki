import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/calculators/greeting.dart';

void main() {
  const cases = [
    (0, 'Good evening'),
    (4, 'Good evening'),
    (5, 'Good morning'),
    (11, 'Good morning'),
    (12, 'Good afternoon'),
    (17, 'Good afternoon'),
    (18, 'Good evening'),
    (23, 'Good evening'),
  ];

  for (final (hour, greeting) in cases) {
    test('$hour:00 to $hour:59 says "$greeting"', () {
      expect(Greeting.forHour(hour), greeting);
    });
  }

  test('the whole line, with and without a name', () {
    expect(Greeting.line(19, 'Ana'), 'Good evening, Ana!');
    expect(Greeting.line(19, null), 'Good evening!');
  });
}
