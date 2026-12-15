import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/utils/date_only.dart';

part 'budget_period.freezed.dart';

/// One budget cycle (ARCHITECTURE.md section 8).
///
/// [key] is `YYYY-MM` of the month the period starts in. [start] and [end]
/// are calendar days (`DateTime.utc`) and both belong to the period.
@freezed
abstract class BudgetPeriod with _$BudgetPeriod {
  const BudgetPeriod._();

  const factory BudgetPeriod({
    required String key,
    required DateTime start,
    required DateTime end,
    required int startDay,
  }) = _BudgetPeriod;

  /// How many periods before today's the app lets the user open or pick.
  static const int maxPeriodsBack = 24;

  /// Months from [fromKey] to [toKey]: `2026-09` to `2026-11` is 2, and
  /// negative when [toKey] is earlier.
  static int monthsBetween(String fromKey, String toKey) =>
      _monthIndex(toKey) - _monthIndex(fromKey);

  /// The key one month after [key]: `2026-12` → `2027-01`.
  static String nextKey(String key) => addMonths(key, 1);

  /// The key [months] after [key] (earlier when negative):
  /// `addMonths('2026-01', -2)` is `2025-11`.
  static String addMonths(String key, int months) {
    final index = _monthIndex(key) + months;
    final year = index ~/ 12;
    final month = index % 12 + 1;
    return '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}';
  }

  static int _monthIndex(String key) {
    final (year, month) = _parseKey(key);
    return year * 12 + month - 1;
  }

  static (int, int) _parseKey(String key) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(key);
    if (match == null) {
      throw FormatException('Expected YYYY-MM', key);
    }
    final month = int.parse(match.group(2)!);
    if (month < 1 || month > 12) {
      throw FormatException('Month must be 01 to 12', key);
    }
    return (int.parse(match.group(1)!), month);
  }

  /// The period whose key is [key], for example `2026-11`.
  factory BudgetPeriod.fromKey(String key, int startDay) {
    final (year, month) = _parseKey(key);
    return BudgetPeriod._forMonth(year, month, startDay);
  }

  /// The period that [date] falls in, given the user's [startDay].
  factory BudgetPeriod.containing(DateTime date, int startDay) {
    final day = DateOnly.of(date);
    // Before the start day means the period began last month.
    final monthOffset = day.day >= startDay ? 0 : -1;
    return BudgetPeriod._forMonth(day.year, day.month + monthOffset, startDay);
  }

  factory BudgetPeriod._forMonth(int year, int month, int startDay) {
    if (startDay < 1 || startDay > 28) {
      throw RangeError.range(startDay, 1, 28, 'startDay');
    }
    // DateTime rolls month 0 and 13 over into the next or previous year,
    // and day 0 into the last day of the month before.
    final start = DateTime.utc(year, month, startDay);
    final end = DateTime.utc(start.year, start.month + 1, startDay - 1);
    final key = DateOnly.toIso(start).substring(0, 7);
    return BudgetPeriod(key: key, start: start, end: end, startDay: startDay);
  }

  BudgetPeriod next() =>
      BudgetPeriod._forMonth(start.year, start.month + 1, startDay);

  BudgetPeriod previous() =>
      BudgetPeriod._forMonth(start.year, start.month - 1, startDay);

  /// Whether the calendar day of [date] is inside this period.
  bool contains(DateTime date) {
    final day = DateOnly.of(date);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}
