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

  test('a week names the second month only when it differs', () {
    expect(
      DateFormatter.week(DateTime.utc(2026, 12, 20), DateTime.utc(2026, 12, 26)),
      'Dec 20 - 26',
    );
    expect(
      DateFormatter.week(DateTime.utc(2026, 12, 27), DateTime.utc(2027, 1, 2)),
      'Dec 27 - Jan 2',
    );
  });

  test('weekday is short', () {
    expect(
      [
        for (var day = 20; day <= 26; day++)
          DateFormatter.weekday(DateTime.utc(2026, 12, day)),
      ],
      ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    );
  });

  test('today and a month are written in full', () {
    final date = DateTime.utc(2026, 12, 26);
    expect(DateFormatter.today(date), 'Saturday, December 26');
    expect(DateFormatter.monthName(date), 'December');
  });

  test('ordinal for every day a budget month can start on', () {
    expect(
      [for (var day = 1; day <= 28; day++) DateFormatter.ordinal(day)],
      [
        ...['1st', '2nd', '3rd', '4th', '5th', '6th', '7th'],
        ...['8th', '9th', '10th', '11th', '12th', '13th', '14th'],
        ...['15th', '16th', '17th', '18th', '19th', '20th', '21st'],
        ...['22nd', '23rd', '24th', '25th', '26th', '27th', '28th'],
      ],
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
