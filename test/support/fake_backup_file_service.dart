import 'dart:convert';
import 'dart:typed_data';

import 'package:trakki/domain/backup/backup_file_service.dart';

/// One file handed to the share sheet.
class SharedFile {
  const SharedFile(this.fileName, this.bytes, this.mimeType);

  final String fileName;
  final Uint8List bytes;
  final String mimeType;

  String get text => utf8.decode(bytes);
}

/// A [BackupFileService] for tests: records shares, and hands back
/// [nextPick] when asked to pick a file.
class FakeBackupFileService implements BackupFileService {
  final List<SharedFile> shared = [];

  /// What the next share sheet reports.
  ShareOutcome shareOutcome = ShareOutcome.shared;

  /// The text the next pick returns. Null is a cancelled picker.
  String? nextPick;

  /// When set, the next pick throws it instead (a file too big, or not
  /// text).
  Object? pickError;

  int picks = 0;
  int leftoverCleanups = 0;

  @override
  Future<ShareOutcome> share({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    shared.add(SharedFile(fileName, bytes, mimeType));
    return shareOutcome;
  }

  @override
  Future<String?> pickText({required int maxBytes}) async {
    picks++;
    final error = pickError;
    if (error != null) {
      throw error;
    }
    return nextPick;
  }

  @override
  Future<void> deleteLeftovers() async {
    leftoverCleanups++;
  }
}
