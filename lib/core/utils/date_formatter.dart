import 'package:intl/intl.dart';

/// The one date format used across the app (PRD.md section 7), so every
/// screen writes dates the same way.
abstract final class DateFormatter {
  static final DateFormat _monthDay = DateFormat('MMM d', 'en_US');
  static final DateFormat _full = DateFormat('MMM d, y', 'en_US');

  /// `Nov 3, 2026`.
  static String day(DateTime date) => _full.format(date);

  /// `Nov 3 - Dec 2, 2026`. Only the end date carries the year, also when
  /// the range crosses into a new year: `Dec 3 - Jan 2, 2027`.
  static String range(DateTime start, DateTime end) =>
      '${_monthDay.format(start)} - ${_full.format(end)}';

  /// `Dec 20 - 26`, or `Dec 27 - Jan 2` when the week crosses a month. No
  /// year: only for the current week.
  static String week(DateTime start, DateTime end) {
    final last = start.month == end.month ? '${end.day}' : _monthDay.format(end);
    return '${_monthDay.format(start)} - $last';
  }

  static final DateFormat _weekday = DateFormat('EEE', 'en_US');

  /// A short chart label: `Sun`.
  static String weekday(DateTime date) => _weekday.format(date);

  static final DateFormat _today = DateFormat('EEEE, MMMM d', 'en_US');
  static final DateFormat _monthName = DateFormat('MMMM', 'en_US');

  /// `Saturday, December 26`. No year: only for today, above Home's greeting.
  static String today(DateTime date) => _today.format(date);

  /// `November`. Only for the month Home's Balance compares with.
  static String monthName(DateTime date) => _monthName.format(date);

  static final DateFormat _month = DateFormat('MMM', 'en_US');
  static final DateFormat _monthShortYear = DateFormat('MMM yy', 'en_US');

  /// A short chart label: `Nov`, or `Nov 26` with [withYear].
  static String shortMonth(DateTime date, {bool withYear = false}) =>
      (withYear ? _monthShortYear : _month).format(date);

  /// A day of the month in words: `1st`, `2nd`, `3rd`, `11th`, `21st`.
  static String ordinal(int day) {
    // 11, 12, and 13 do not follow their last digit.
    final suffix = day >= 11 && day <= 13
        ? 'th'
        : switch (day % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$day$suffix';
  }
}
