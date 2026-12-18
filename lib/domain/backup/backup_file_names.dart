import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';

/// File names for exports, dated with the phone's local day.
abstract final class BackupFileNames {
  static const String backupPrefix = 'trakki-backup-';
  static const String csvPrefix = 'trakki-transactions-';

  /// `trakki-backup-2026-12-18.json`.
  static String backup(Clock clock) =>
      '$backupPrefix${DateOnly.toIso(DateOnly.today(clock))}.json';

  /// `trakki-transactions-2026-12-18.csv`.
  static String transactionsCsv(Clock clock) =>
      '$csvPrefix${DateOnly.toIso(DateOnly.today(clock))}.csv';

  /// Whether [fileName] is one this app exported, so leftovers can be
  /// cleaned up without touching anything else.
  static bool isExport(String fileName) =>
      fileName.startsWith(backupPrefix) || fileName.startsWith(csvPrefix);
}
