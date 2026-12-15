import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/utils/date_formatter.dart';

void main() {
  test('day uses the PRD format', () {
    expect(DateFormatter.day(DateTime.utc(2026, 11, 3)), 'Nov 3, 2026');
  });

  test('range inside one year', () {
    expect(
      DateFormatter.range(DateTime.utc(2026, 11, 3), DateTime.utc(2026, 12, 2)),
      'Nov 3 - Dec 2, 2026',
    );
  });

  test('range across a new year shows only the end year', () {
    expect(
      DateFormatter.range(DateTime.utc(2026, 12, 3), DateTime.utc(2027, 1, 2)),
      'Dec 3 - Jan 2, 2027',
    );
  });

  test('a calendar month with start day 1', () {
    expect(
      DateFormatter.range(DateTime.utc(2026, 2, 1), DateTime.utc(2026, 2, 28)),
      'Feb 1 - Feb 28, 2026',
    );
  });

  test('short month for chart labels, with a two digit year on request', () {
    expect(DateFormatter.shortMonth(DateTime.utc(2026, 11, 3)), 'Nov');
    expect(
      DateFormatter.shortMonth(DateTime.utc(2027, 1, 3), withYear: true),
      'Jan 27',
    );
  });
}
