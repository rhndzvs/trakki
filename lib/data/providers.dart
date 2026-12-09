import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/domain.dart';
import 'app_database.dart';
import 'repositories/entry_repository.dart';
import 'repositories/month_repository.dart';
import 'repositories/settings_repository.dart';

/// The app database. Tests override this with an in-memory database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);
final monthRepositoryProvider = Provider(
  (ref) => MonthRepository(ref.watch(databaseProvider)),
);
final entryRepositoryProvider = Provider(
  (ref) => EntryRepository(ref.watch(databaseProvider)),
);

/// Saved settings; null before setup is completed.
final settingsProvider = StreamProvider<BudgetSettings?>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

final monthsProvider = StreamProvider<List<MonthRecord>>(
  (ref) => ref.watch(monthRepositoryProvider).watchAll(),
);

final entriesByMonthProvider = StreamProvider<Map<int, List<Entry>>>(
  (ref) => ref.watch(entryRepositoryProvider).watchByMonth(),
);

/// Everything a screen needs about one month: the record, its date span,
/// its entries and the calculated budget.
class MonthView {
  const MonthView({
    required this.record,
    required this.span,
    required this.entries,
    required this.budget,
  });

  final MonthRecord record;
  final MonthSpan span;
  final List<Entry> entries;
  final MonthBudget budget;
}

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
      _buildView(record, s, entries.requireValue[record.id] ?? const []),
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

MonthView _buildView(
  MonthRecord record,
  BudgetSettings s,
  List<Entry> entries,
) {
  return MonthView(
    record: record,
    span: monthSpanFor(
      year: record.year,
      month: record.month,
      internshipStart: s.internshipStart,
      internshipEnd: s.internshipEnd,
    ),
    entries: entries,
    budget: calculateMonth(
      inputs: record.inputs,
      commuteRatePerDay: s.commuteRatePerDay,
      maxMonthlyCommuteBudget: s.maxMonthlyCommuteBudget,
      entries: entries,
    ),
  );
}
