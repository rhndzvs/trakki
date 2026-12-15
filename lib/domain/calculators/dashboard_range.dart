import '../models/budget_period.dart';

/// Why a custom range cannot be used.
enum DashboardRangeError { fromAfterTo, fromTooFarBack, toInFuture }

/// The range of periods the Overview shows (PRD 6.8).
sealed class DashboardRange {
  const DashboardRange();

  /// Validates and resolves the range against today's period
  /// ([currentKey]) and the first period with data ([firstActiveKey]).
  ///
  /// - The last key is never after [currentKey].
  /// - The first key is never before [firstActiveKey].
  /// - Periods in between are all kept, active or not, so time is not
  ///   skipped.
  ///
  /// Empty when there is no active period, or when the range ends before
  /// the first one.
  List<String> resolve({
    required String currentKey,
    required String? firstActiveKey,
  }) {
    if (firstActiveKey == null) {
      return const [];
    }
    final asked = bounds(currentKey);
    final start = asked.from.compareTo(firstActiveKey) < 0
        ? firstActiveKey
        : asked.from;
    final end = asked.to.compareTo(currentKey) > 0 ? currentKey : asked.to;
    if (start.compareTo(end) > 0) {
      return const [];
    }
    return [
      for (var k = start; k.compareTo(end) <= 0; k = BudgetPeriod.nextKey(k)) k,
    ];
  }

  /// The keys the preset asks for, before any clamping. All time starts at
  /// the oldest possible key, so the first active period decides.
  ({String from, String to}) bounds(String currentKey);
}

class ThisPeriodRange extends DashboardRange {
  const ThisPeriodRange();

  @override
  ({String from, String to}) bounds(String currentKey) =>
      (from: currentKey, to: currentKey);

  @override
  bool operator ==(Object other) => other is ThisPeriodRange;

  @override
  int get hashCode => (ThisPeriodRange).hashCode;
}

/// The last [count] periods, ending with today's.
class LastPeriodsRange extends DashboardRange {
  const LastPeriodsRange(this.count) : assert(count > 0);

  final int count;

  @override
  ({String from, String to}) bounds(String currentKey) =>
      (from: BudgetPeriod.addMonths(currentKey, -(count - 1)), to: currentKey);

  @override
  bool operator ==(Object other) =>
      other is LastPeriodsRange && other.count == count;

  @override
  int get hashCode => Object.hash(LastPeriodsRange, count);
}

class AllTimeRange extends DashboardRange {
  const AllTimeRange();

  /// Earlier than any real key; `resolve` starts at the first active one.
  static const String _beginning = '0000-01';

  @override
  ({String from, String to}) bounds(String currentKey) =>
      (from: _beginning, to: currentKey);

  @override
  bool operator ==(Object other) => other is AllTimeRange;

  @override
  int get hashCode => (AllTimeRange).hashCode;
}

/// From [fromKey] to [toKey], both included.
class CustomRange extends DashboardRange {
  const CustomRange({required this.fromKey, required this.toKey});

  final String fromKey;
  final String toKey;

  /// The rule this range breaks for today's period [currentKey], or null.
  /// Checked in this order: From after To, From more than
  /// [BudgetPeriod.maxPeriodsBack] periods back, To after today's period.
  DashboardRangeError? validate(String currentKey) {
    if (fromKey.compareTo(toKey) > 0) {
      return DashboardRangeError.fromAfterTo;
    }
    if (BudgetPeriod.monthsBetween(fromKey, currentKey) >
        BudgetPeriod.maxPeriodsBack) {
      return DashboardRangeError.fromTooFarBack;
    }
    if (toKey.compareTo(currentKey) > 0) {
      return DashboardRangeError.toInFuture;
    }
    return null;
  }

  /// This range moved into the allowed bounds for [currentKey]: each end
  /// clamped to [maxPeriodsBack, today], and From never after To. Used when
  /// today's period changes under a saved range (a new day, or a new
  /// month start day).
  CustomRange clamped(String currentKey) {
    final earliest = BudgetPeriod.addMonths(
      currentKey,
      -BudgetPeriod.maxPeriodsBack,
    );
    String clamp(String key) => key.compareTo(earliest) < 0
        ? earliest
        : key.compareTo(currentKey) > 0
        ? currentKey
        : key;
    final to = clamp(toKey);
    final from = clamp(fromKey);
    return CustomRange(fromKey: from.compareTo(to) > 0 ? to : from, toKey: to);
  }

  @override
  ({String from, String to}) bounds(String currentKey) {
    final c = clamped(currentKey);
    return (from: c.fromKey, to: c.toKey);
  }

  @override
  bool operator ==(Object other) =>
      other is CustomRange && other.fromKey == fromKey && other.toKey == toKey;

  @override
  int get hashCode => Object.hash(fromKey, toKey);
}
