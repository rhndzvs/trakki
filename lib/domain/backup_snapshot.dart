import 'budget_settings.dart';
import 'entry.dart';
import 'month_inputs.dart';

/// One month in a backup: which month, its inputs and its entries.
class BackupMonth {
  const BackupMonth({
    required this.year,
    required this.month,
    required this.inputs,
    required this.entries,
  });

  final int year;
  final int month;
  final MonthInputs inputs;
  final List<Entry> entries;
}

/// Everything Trakki stores, as written to and read from a backup file.
class BackupSnapshot {
  const BackupSnapshot({required this.settings, required this.months});

  final BudgetSettings settings;

  /// Oldest first.
  final List<BackupMonth> months;

  int get entryCount => months.fold(0, (n, m) => n + m.entries.length);
}
