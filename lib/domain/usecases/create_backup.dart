import 'dart:convert';

import '../../core/utils/clock.dart';
import '../backup/backup_document.dart';
import '../backup/backup_file_names.dart';
import '../backup/backup_file_service.dart';
import '../backup/backup_store.dart';

/// Builds a backup file of everything on the phone and opens the share
/// sheet for it (ARCHITECTURE.md, Backup and restore).
class CreateBackup {
  CreateBackup({
    required this._reader,
    required this._files,
    required this._clock,
  });

  final BackupReader _reader;
  final BackupFileService _files;
  final Clock _clock;

  Future<ShareOutcome> call() async {
    final document = await _reader.readAll();
    return _files.share(
      fileName: BackupFileNames.backup(_clock),
      bytes: utf8.encode(jsonEncode(document.toJson())),
      mimeType: BackupFormat.jsonMimeType,
    );
  }
}
