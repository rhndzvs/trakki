import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/backup/backup_files.dart';

/// The system file dialogs. Tests override this with a fake.
final backupFilesProvider = Provider<BackupFiles>(
  (ref) => const FilePickerBackupFiles(),
);
