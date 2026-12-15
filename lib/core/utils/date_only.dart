import 'clock.dart';

/// Helpers for calendar dates with no time of day.
///
/// Dates are held as `DateTime.utc(y, m, d)` so time zones and daylight
/// saving can never shift them to another day.
abstract final class DateOnly {
  /// Today's date on the phone's calendar. The clock gives UTC, which can
  /// still be yesterday in the morning in Manila, so convert to local first.
  static DateTime today(Clock clock) => of(clock().toLocal());

  /// Strips the time and keeps the calendar day as written.
  static DateTime of(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  /// `2026-11-03` style text. Sorts correctly as a plain string.
  static String toIso(DateTime value) {
    final y = value.year.toString().padLeft(4, '0');
    final m = value.month.toString().padLeft(2, '0');
    final d = value.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD`. Throws [FormatException] on anything else.
  static DateTime parseIso(String text) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', text);
    }
    final date = DateTime.utc(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    if (toIso(date) != text) {
      throw FormatException('Not a real calendar date', text);
    }
    return date;
  }
}
