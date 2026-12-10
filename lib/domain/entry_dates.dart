/// Dates an itemized entry can have. An entry belongs to a calendar month
/// and may fall on any day of it, weekends included, even in a partial
/// first or last internship month.
library;

/// First and last day of [year]/[month].
({DateTime first, DateTime last}) entryDateRange(int year, int month) =>
    (first: DateTime(year, month), last: DateTime(year, month + 1, 0));

/// [today] when it falls in [year]/[month], otherwise the month's first day.
DateTime defaultEntryDate(int year, int month, DateTime today) {
  final range = entryDateRange(year, month);
  final day = DateTime(today.year, today.month, today.day);
  return day.isBefore(range.first) || day.isAfter(range.last)
      ? range.first
      : day;
}
