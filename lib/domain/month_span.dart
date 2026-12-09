import 'calendar.dart';

/// One calendar month of the internship, clipped to the internship period.
/// The first and last months are usually partial.
class MonthSpan {
  MonthSpan({
    required this.year,
    required this.month,
    required DateTime start,
    required DateTime end,
  }) : start = dateOnly(start),
       end = dateOnly(end);

  final int year;
  final int month;

  /// First day of the month that falls inside the internship.
  final DateTime start;

  /// Last day of the month that falls inside the internship (inclusive).
  final DateTime end;

  /// Stable key for storage and lookups, e.g. `2026-11`.
  String get key => monthKey(year, month);

  /// Weekdays inside this span. The default number of internship days.
  int get defaultInternshipDays => countWeekdays(start, end);

  @override
  bool operator ==(Object other) =>
      other is MonthSpan &&
      other.year == year &&
      other.month == month &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(year, month, start, end);

  @override
  String toString() => 'MonthSpan($key, $start – $end)';
}

String monthKey(int year, int month) =>
    '$year-${month.toString().padLeft(2, '0')}';

/// Splits the internship period into calendar months, both ends inclusive.
/// Nov 3, 2026 to May 3, 2027 gives 7 months. Returns an empty list when
/// [end] is before [start].
List<MonthSpan> generateMonths(DateTime start, DateTime end) {
  final first = dateOnly(start);
  final last = dateOnly(end);
  final months = <MonthSpan>[];
  if (last.isBefore(first)) return months;
  var year = first.year;
  var month = first.month;
  // Compare months as a single number, e.g. 2026-11 → 24323.
  final lastIndex = last.year * 12 + last.month;
  while (year * 12 + month <= lastIndex) {
    final monthStart = DateTime.utc(year, month);
    final monthEnd = lastDayOfMonth(year, month);
    months.add(
      MonthSpan(
        year: year,
        month: month,
        start: monthStart.isBefore(first) ? first : monthStart,
        end: monthEnd.isAfter(last) ? last : monthEnd,
      ),
    );
    month++;
    if (month > 12) {
      month = 1;
      year++;
    }
  }
  return months;
}

/// What to do with stored months after the internship dates change.
class MonthReconciliation {
  const MonthReconciliation({
    required this.toCreate,
    required this.outsideRange,
  });

  /// Months in the new period that have no stored record yet.
  final List<MonthSpan> toCreate;

  /// Keys of stored months that now fall outside the period. These are kept,
  /// never deleted automatically; the UI can flag them to the user.
  final List<String> outsideRange;
}

MonthReconciliation reconcileMonths({
  required Iterable<String> existingKeys,
  required DateTime start,
  required DateTime end,
}) {
  final months = generateMonths(start, end);
  final existing = existingKeys.toSet();
  final newKeys = months.map((m) => m.key).toSet();
  return MonthReconciliation(
    toCreate: months.where((m) => !existing.contains(m.key)).toList(),
    outsideRange: existing.where((k) => !newKeys.contains(k)).toList()..sort(),
  );
}

/// The span for a stored month. Inside the internship it is clipped to the
/// internship dates; a month left outside the period (after the dates were
/// changed) gets its full calendar month.
MonthSpan monthSpanFor({
  required int year,
  required int month,
  required DateTime internshipStart,
  required DateTime internshipEnd,
}) {
  final monthStart = DateTime.utc(year, month);
  final monthEnd = lastDayOfMonth(year, month);
  final first = dateOnly(internshipStart);
  final last = dateOnly(internshipEnd);
  final start = monthStart.isBefore(first) ? first : monthStart;
  final end = monthEnd.isAfter(last) ? last : monthEnd;
  if (end.isBefore(start)) {
    return MonthSpan(
      year: year,
      month: month,
      start: monthStart,
      end: monthEnd,
    );
  }
  return MonthSpan(year: year, month: month, start: start, end: end);
}
