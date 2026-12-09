import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Saving and choosing backup files. Behind an interface so tests can use a
/// fake instead of the system file dialogs.
abstract interface class BackupFiles {
  /// Saves [bytes] as [fileName]. On web this is a browser download.
  /// Returns false if the user cancelled.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Lets the user choose a backup file. Returns null if they cancelled.
  Future<Uint8List?> pick();
}

class FilePickerBackupFiles implements BackupFiles {
  const FilePickerBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
      dialogTitle: 'Save Trakki backup',
    );
    // On web the file is handed to the browser as a download and saveFile
    // always returns null, so null there does not mean cancelled.
    return kIsWeb || uri != null;
  }

  @override
  Future<Uint8List?> pick() async {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Choose a Trakki backup',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    return file?.readAsBytes();
  }
}
