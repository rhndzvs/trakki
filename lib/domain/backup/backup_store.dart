import 'backup_document.dart';

/// Reads everything a backup holds, in one consistent read.
abstract interface class BackupReader {
  /// Live rows of every table, ids and timestamps unchanged. Never
  /// calculated totals.
  Future<BackupDocument> readAll();
}

/// Replaces everything on the device with a backup.
abstract interface class BackupWriter {
  /// Deletes every row of every table (soft-deleted ones too: the one hard
  /// delete in the app) and inserts [document]'s rows, all in one database
  /// transaction. If anything fails, nothing changes.
  ///
  /// The settings row is saved with `onboarding_done` true, because a
  /// restored phone is set up.
  Future<void> replaceAll(BackupDocument document);
}
