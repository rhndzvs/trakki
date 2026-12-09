import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/month_view.dart';
import 'entries_provider.dart';
import 'months_provider.dart';
import 'settings_provider.dart';

/// Calculated results for every stored month, oldest first. Updates live when
/// settings, month inputs or entries change. Empty before setup.
final monthViewsProvider = Provider<AsyncValue<List<MonthView>>>((ref) {
  final settings = ref.watch(settingsProvider);
  final months = ref.watch(monthsProvider);
  final entries = ref.watch(entriesByMonthProvider);

  for (final source in [settings, months, entries]) {
    if (source.hasError) {
      return AsyncValue.error(source.error!, source.stackTrace!);
    }
  }
  if (!settings.hasValue || !months.hasValue || !entries.hasValue) {
    return const AsyncValue.loading();
  }

  final s = settings.requireValue;
  if (s == null) return const AsyncValue.data([]);

  return AsyncValue.data([
    for (final record in months.requireValue)
      buildMonthView(record, s, entries.requireValue[record.id] ?? const []),
  ]);
});

/// One month's view by id; null when the month does not exist.
final monthViewProvider = Provider.family<AsyncValue<MonthView?>, int>((
  ref,
  monthId,
) {
  return ref
      .watch(monthViewsProvider)
      .whenData(
        (views) => views.where((v) => v.record.id == monthId).firstOrNull,
      );
});
