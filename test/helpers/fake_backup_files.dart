import 'dart:typed_data';

import 'package:trakki/data/backup/backup_files.dart';

/// Stands in for the system file dialogs: remembers what was saved, and
/// hands back [toPick] when asked to choose a file.
class FakeBackupFiles implements BackupFiles {
  String? savedName;
  Uint8List? savedBytes;
  List<int>? toPick;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    savedName = fileName;
    savedBytes = bytes;
    return true;
  }

  @override
  Future<Uint8List?> pick() async =>
      toPick == null ? null : Uint8List.fromList(toPick!);
}
