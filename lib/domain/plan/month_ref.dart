import '../calendar.dart';

/// One calendar month, such as November 2026. Months can be compared,
/// counted and stepped through.
class MonthRef implements Comparable<MonthRef> {
  const MonthRef(this.year, this.month) : assert(month >= 1 && month <= 12);

  factory MonthRef.of(DateTime date) => MonthRef(date.year, date.month);

  factory MonthRef.fromOrdinal(int ordinal) =>
      MonthRef(ordinal ~/ 12, ordinal % 12 + 1);

  /// Parses a key such as `2027-02`, or returns null.
  static MonthRef? tryParse(String key) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(key);
    if (match == null) return null;
    final month = int.parse(match.group(2)!);
    if (month < 1 || month > 12) return null;
    return MonthRef(int.parse(match.group(1)!), month);
  }

  final int year;
  final int month;

  /// Months counted from year 0, so months can be subtracted.
  int get ordinal => year * 12 + month - 1;

  /// Stable key for storage and lookups, such as `2026-11`.
  String get key => '$year-${month.toString().padLeft(2, '0')}';

  DateTime get firstDay => DateTime.utc(year, month);
  DateTime get lastDay => lastDayOfMonth(year, month);
  int get dayCount => lastDay.day;

  MonthRef operator +(int months) => MonthRef.fromOrdinal(ordinal + months);

  /// The number of months from [other] to this month.
  int monthsAfter(MonthRef other) => ordinal - other.ordinal;

  bool operator <(MonthRef other) => ordinal < other.ordinal;
  bool operator <=(MonthRef other) => ordinal <= other.ordinal;
  bool operator >(MonthRef other) => ordinal > other.ordinal;
  bool operator >=(MonthRef other) => ordinal >= other.ordinal;

  /// The later of two months.
  static MonthRef later(MonthRef a, MonthRef b) => a >= b ? a : b;

  @override
  int compareTo(MonthRef other) => ordinal.compareTo(other.ordinal);

  @override
  bool operator ==(Object other) =>
      other is MonthRef && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => key;
}
