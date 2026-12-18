import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/backup/backup_file_names.dart';
import '../../domain/backup/backup_file_service.dart';

/// The real [BackupFileService] (ARCHITECTURE.md, Backup and restore).
///
/// The only file that imports `share_plus`, `file_picker`, or
/// `path_provider`; a test keeps it that way. Files go to the app's private
/// cache, never public storage, and need no permission.
class PlatformBackupFileService implements BackupFileService {
  const PlatformBackupFileService();

  /// Where exports are written, inside the app cache.
  static const String _exportsFolder = 'exports';

  /// share_plus copies each shared file here and empties it on its next
  /// share. Our files in it are leftovers too.
  static const String _sharePlusFolder = 'share_plus';

  Future<Directory> _cacheFolder(String name) async {
    final cache = await getTemporaryDirectory();
    return Directory('${cache.path}${Platform.pathSeparator}$name');
  }

  @override
  Future<ShareOutcome> share({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    await deleteLeftovers();
    final folder = await _cacheFolder(_exportsFolder);
    await folder.create(recursive: true);
    final file = File('${folder.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);
    // Not deleted after the sheet closes: the app it went to may still be
    // reading it. The next export or the next app start removes it.
    final result = await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
    return result.status == ShareResultStatus.dismissed
        ? ShareOutcome.dismissed
        : ShareOutcome.shared;
  }

  @override
  Future<String?> pickText({required int maxBytes}) async {
    try {
      final picked = await FilePicker.pickFiles();
      final file = picked.firstOrNull;
      if (file == null) {
        return null;
      }
      final length = await file.length();
      if (length != null && length > maxBytes) {
        throw BackupFileTooLargeException(length);
      }
      final bytes = await file.xFile.readAsBytes();
      if (bytes.length > maxBytes) {
        throw BackupFileTooLargeException(bytes.length);
      }
      // Throws FormatException when the file is not UTF-8 text.
      return utf8.decode(bytes);
    } finally {
      // file_picker copies the picked file into the cache. The copy goes on
      // every path (read, cancelled, too big, unreadable), before the text
      // is even checked, so a refused file leaves nothing behind either.
      await FilePicker.clearTemporaryFiles();
    }
  }

  @override
  Future<void> deleteLeftovers() async {
    for (final name in [_exportsFolder, _sharePlusFolder]) {
      final folder = await _cacheFolder(name);
      if (!folder.existsSync()) {
        continue;
      }
      await for (final entry in folder.list()) {
        final fileName = entry.uri.pathSegments.last;
        if (entry is File && BackupFileNames.isExport(fileName)) {
          await entry.delete();
        }
      }
    }
  }
}
