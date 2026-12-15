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
}
