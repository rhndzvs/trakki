import '../../../data/backup/backup_codec.dart';
import '../../../domain/domain.dart';
import '../../../core/formatters/formatters.dart';

/// Plain-language text for backup, import and reset: what happened and what
/// to do next.
abstract final class BackupMessages {
  static String fileName(DateTime now) =>
      'trakki-backup-${now.year}-${_two(now.month)}-${_two(now.day)}.json';

  static String saved(String fileName) =>
      'Backup saved as $fileName. Keep it somewhere safe.';

  static const exportCancelled = 'Backup not saved. Nothing was changed.';

  static const exportFailed =
      "Couldn't create the backup. Your data is safe. Try again.";

  static const importFailedTitle = "Can't import this file";

  static String problem(BackupProblem problem) => switch (problem) {
    BackupProblem.notJson || BackupProblem.notTrakki =>
      "This file isn't a Trakki backup. Choose a .json file that Trakki "
          'saved with "Export backup".',
    BackupProblem.newerVersion =>
      'This backup was made by a newer version of Trakki. Update the app, '
          'then import it again.',
    BackupProblem.invalidData =>
      'This backup is damaged or was edited, so some values are missing or '
          "impossible. Choose another backup. Nothing was changed.",
    BackupProblem.tooLarge =>
      "This file is too large to be a Trakki backup. Choose the .json file "
          'that Trakki saved.',
  };

  static const importReadFailed =
      "Couldn't read that file. Check that it's still there and try again.";

  static const importConfirmTitle = 'Replace all your data?';

  static String importConfirm({
    required BackupSnapshot backup,
    required int currentMonths,
    required int currentEntries,
  }) {
    final s = backup.settings;
    return 'This backup covers '
        '${Formatters.dateRange(s.internshipStart, s.internshipEnd)} with '
        '${_count(backup.months.length, 'month')} and '
        '${_count(backup.entryCount, 'entry', 'entries')}.\n\n'
        'Importing replaces everything on this device, including your '
        '${_count(currentMonths, 'month')} and '
        '${_count(currentEntries, 'entry', 'entries')}. '
        "This can't be undone.";
  }

  static const importConfirmAction = 'Replace my data';

  static const imported = 'Backup imported. Your data has been restored.';

  static const importSaveFailed =
      "Couldn't import the backup. Your data hasn't changed. Try again.";

  static const resetTitle = 'Delete all data?';

  /// Leave [months] and [entries] null if they could not be counted.
  static String resetConfirm({int? months, int? entries}) {
    final what = months == null || entries == null
        ? 'months and entries'
        : '${_count(months, 'month')} and ${_count(entries, 'entry', 'entries')}';
    return 'This deletes your settings, $what, then takes you back to '
        "setup. This can't be undone.\n\n"
        'To keep a copy, cancel and use "Export backup" first.';
  }

  static const resetAction = 'Delete everything';

  static const resetFailed =
      "Couldn't delete your data. Nothing was changed. Try again.";

  static String _count(int n, String one, [String? many]) =>
      '$n ${n == 1 ? one : (many ?? '${one}s')}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
