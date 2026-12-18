import 'dart:typed_data';

/// What happened to a share sheet.
enum ShareOutcome {
  /// The user picked an app to send the file to.
  shared,

  /// The user closed the sheet without picking one.
  dismissed,
}

/// Thrown by [BackupFileService.pickText] when the picked file is over the
/// size limit. Thrown before the file is read.
class BackupFileTooLargeException implements Exception {
  const BackupFileTooLargeException(this.bytes);

  final int bytes;

  @override
  String toString() => 'BackupFileTooLargeException($bytes bytes)';
}

/// Sharing and picking files (ARCHITECTURE.md, Backup and restore).
///
/// Screens and use cases only see this interface. The real implementation
/// is the one place that uses the share and file picker packages; tests use
/// a fake.
abstract interface class BackupFileService {
  /// Writes [bytes] to a private cache file named [fileName] and opens the
  /// share sheet for it. The file is kept, because the app it goes to may
  /// still be reading it after the sheet closes; leftovers are removed by
  /// [deleteLeftovers].
  Future<ShareOutcome> share({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  /// Lets the user pick a file and returns its text, or null if they
  /// cancelled. Throws [BackupFileTooLargeException] for a file over
  /// [maxBytes], and [FormatException] for one that is not UTF-8 text.
  Future<String?> pickText({required int maxBytes});

  /// Deletes backup and CSV files left in the cache by earlier exports.
  Future<void> deleteLeftovers();
}
