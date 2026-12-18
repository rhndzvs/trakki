import '../../../domain/backup/backup_parser.dart';

/// Every line the backup screens show (DESIGN.md section 14: short, plain,
/// no "JSON"; the file is "a backup file").
abstract final class BackupMessages {
  static const String backupReady = 'Backup file ready';
  static const String csvReady = 'Transactions file ready';
  static const String csvEmpty = 'No transactions to export yet.';
  static const String restored = 'Backup restored';

  static const String backupFailed =
      "We couldn't make the backup file. Please try again.";
  static const String csvFailed =
      "We couldn't make the transactions file. Please try again.";
  static const String pickFailed =
      "We couldn't open that file. Nothing was changed.";
  static const String restoreFailed =
      "We couldn't restore that backup, so nothing was changed. "
      'Please try again.';

  static const String unencrypted =
      'This file is not encrypted. Keep it somewhere private, like your own '
      'cloud storage.';
  static const String replaceWarning =
      'Restoring replaces everything on this phone. This cannot be undone. '
      'Back up first if you want to keep what is here.';

  static String forProblem(BackupProblem problem) => switch (problem) {
    BackupProblem.tooLarge =>
      'This file is too big to be a Trakki backup. Nothing was changed.',
    BackupProblem.notJson || BackupProblem.notTrakkiBackup =>
      "This isn't a Trakki backup file. Nothing was changed.",
    BackupProblem.newerVersion =>
      'This backup was made by a newer version of Trakki. Update the app, '
          'then try again.',
    BackupProblem.unknownVersion =>
      "This backup comes from a version of Trakki this app can't read. "
          'Nothing was changed.',
    BackupProblem.missingTable ||
    BackupProblem.badField ||
    BackupProblem.badValue ||
    BackupProblem.duplicateId ||
    BackupProblem.duplicateLiveKey ||
    BackupProblem.missingReference ||
    BackupProblem.settingsMissing =>
      'This backup file is damaged or incomplete. Nothing was changed.',
  };
}
