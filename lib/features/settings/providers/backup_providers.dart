import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/backup/backup_files.dart';
import '../../../data/providers/database_provider.dart';
import '../../../data/repositories/backup_repository.dart';

final backupRepositoryProvider = Provider(
  (ref) => BackupRepository(ref.watch(databaseProvider)),
);

/// The system file dialogs. Tests override this with a fake.
final backupFilesProvider = Provider<BackupFiles>(
  (ref) => const FilePickerBackupFiles(),
);
