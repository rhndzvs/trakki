import 'calendar.dart';

/// One calendar month of a plan, clipped to the plan's dates. The first
/// and last months may be partial.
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

  /// First day of the month that falls inside the plan.
  final DateTime start;

  /// Last day of the month that falls inside the plan (inclusive).
  final DateTime end;

  /// Calendar days in this span, weekends included.
  int get dayCount => end.difference(start).inDays + 1;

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
  String toString() => 'MonthSpan($year-$month, $start – $end)';
}
