import 'month_span.dart';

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
