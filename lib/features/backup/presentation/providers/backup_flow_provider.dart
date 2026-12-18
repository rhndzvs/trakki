import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/backup/backup_file_service.dart';
import '../../../../domain/usecases/export_transactions_csv.dart';
import '../../../../domain/usecases/restore_backup.dart';
import '../backup_messages.dart';

enum BackupTask { backup, restore, csv }

class BackupFlowState {
  const BackupFlowState({this.busy, this.error});

  /// The task running now, or null. Only one runs at a time.
  final BackupTask? busy;

  /// A plain-language reason the last task failed, shown in a banner.
  final String? error;
}

/// Back up, export, and pick a backup to restore, for Settings and the
/// Welcome step (ARCHITECTURE.md, Backup and restore). Goes only through
/// the use cases, never the file packages. Auto-disposed: the screen that
/// shows it keeps it alive.
final backupFlowProvider =
    NotifierProvider.autoDispose<BackupFlow, BackupFlowState>(BackupFlow.new);

class BackupFlow extends Notifier<BackupFlowState> {
  @override
  BackupFlowState build() => const BackupFlowState();

  void clearError() {
    if (state.error != null) {
      state = BackupFlowState(busy: state.busy);
    }
  }

  /// Shares a backup file. Returns the snackbar text, or null when there is
  /// nothing to say (the sheet was dismissed, or it failed: see [state]).
  Future<String?> backUp() => _run(
    BackupTask.backup,
    BackupMessages.backupFailed,
    () async {
      final outcome = await ref.read(createBackupProvider)();
      return outcome == ShareOutcome.shared ? BackupMessages.backupReady : null;
    },
  );

  /// Shares the transactions CSV. Returns the snackbar text, or null.
  Future<String?> exportCsv() =>
      _run(BackupTask.csv, BackupMessages.csvFailed, () async {
        final result = await ref.read(exportTransactionsCsvProvider)();
        return switch (result) {
          CsvExportResult.shared => BackupMessages.csvReady,
          CsvExportResult.dismissed => null,
          CsvExportResult.empty => BackupMessages.csvEmpty,
        };
      });

  /// Opens the picker and checks the file. Returns it when it can be
  /// restored. A cancelled picker returns null with no error; a bad file
  /// returns null and sets [BackupFlowState.error]. Changes no data.
  Future<RestorePicked?> pickBackup() async {
    RestorePicked? picked;
    await _run(BackupTask.restore, BackupMessages.pickFailed, () async {
      switch (await ref.read(restoreBackupProvider).pick()) {
        case final RestorePicked p:
          picked = p;
        case RestoreCancelled():
          break;
        case RestoreRefused(:final problem):
          throw _Refused(BackupMessages.forProblem(problem));
      }
      return null;
    });
    return picked;
  }

  Future<String?> _run(
    BackupTask task,
    String failure,
    Future<String?> Function() work,
  ) async {
    if (state.busy != null) {
      return null;
    }
    state = BackupFlowState(busy: task);
    String? error;
    String? message;
    try {
      message = await work();
    } on _Refused catch (e) {
      error = e.message;
    } on Object {
      error = failure;
    }
    if (ref.mounted) {
      state = BackupFlowState(error: error);
    }
    return message;
  }
}

class _Refused implements Exception {
  const _Refused(this.message);

  final String message;
}
