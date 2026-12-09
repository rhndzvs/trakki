/// Date helpers. All dates are treated as calendar days with no time part.
library;

/// Strips the time part and time zone, so day arithmetic is never affected
/// by daylight saving changes.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Number of Monday–Friday days from [start] to [end], both inclusive.
/// Returns 0 when [end] is before [start].
int countWeekdays(DateTime start, DateTime end) {
  var day = dateOnly(start);
  final last = dateOnly(end);
  var count = 0;
  while (!day.isAfter(last)) {
    if (day.weekday <= DateTime.friday) count++;
    day = day.add(const Duration(days: 1));
  }
  return count;
}

/// Last calendar day of the given month.
DateTime lastDayOfMonth(int year, int month) =>
    DateTime.utc(year, month + 1, 0);
