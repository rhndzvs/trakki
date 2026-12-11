import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/plan/backup/plan_backup_codec.dart';
import '../../../data/providers/clock_provider.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/plan/plan_domain.dart';
import '../providers/backup_providers.dart';
import 'backup_messages.dart';
import 'confirm_dialog.dart';
import 'settings_row.dart';

/// Settings rows to export all data to a JSON file, or restore it from one.
class BackupRows extends ConsumerStatefulWidget {
  const BackupRows({super.key});

  @override
  ConsumerState<BackupRows> createState() => _BackupRowsState();
}

class _BackupRowsState extends ConsumerState<BackupRows> {
  bool _busy = false;

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() => _run(() async {
    final now = ref.read(clockProvider).now();
    final fileName = BackupMessages.fileName(now);
    try {
      final snapshot = await ref.read(planBackupRepositoryProvider).read();
      if (snapshot == null) throw StateError('Nothing to back up');
      final json = PlanBackupCodec.encode(snapshot, exportedAt: now);
      final saved = await ref
          .read(backupFilesProvider)
          .save(fileName, utf8.encode(json));
      _tell(
        saved ? BackupMessages.saved(fileName) : BackupMessages.exportCancelled,
      );
    } catch (_) {
      _tell(BackupMessages.exportFailed);
    }
  });

  Future<void> _import() => _run(() async {
    final List<int>? bytes;
    try {
      bytes = await ref.read(backupFilesProvider).pick();
    } catch (_) {
      return _tell(BackupMessages.importReadFailed);
    }
    if (bytes == null || !mounted) return; // Cancelled.

    final PlanSnapshot backup;
    try {
      backup = PlanBackupCodec.decodeBytes(bytes);
    } on PlanBackupException catch (e) {
      if (!mounted) return;
      return showMessageDialog(
        context,
        title: BackupMessages.importFailedTitle,
        message: BackupMessages.problem(e.problem),
      );
    }

    // Read fresh from the database: providers for screens that are not on
    // show can be paused, so their counts may be out of date.
    final PlanSnapshot? current;
    try {
      current = await ref.read(planBackupRepositoryProvider).read();
    } catch (_) {
      return _tell(BackupMessages.importSaveFailed);
    }
    if (!mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: BackupMessages.importConfirmTitle,
      message: BackupMessages.importConfirm(
        backup: backup,
        currentMonths: current?.months.length ?? 0,
        currentEntries: current?.entries.length ?? 0,
      ),
      confirmLabel: BackupMessages.importConfirmAction,
    );
    if (!confirmed) return;

    try {
      await ref.read(planBackupRepositoryProvider).replaceAll(backup);
      _tell(BackupMessages.imported);
    } catch (_) {
      _tell(BackupMessages.importSaveFailed);
    }
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SettingsRow(
          icon: Icons.download_rounded,
          title: 'Export backup',
          subtitle: 'Save all your data to a file',
          onTap: _busy ? null : _export,
        ),
        const SettingsDivider(),
        SettingsRow(
          icon: Icons.upload_rounded,
          title: 'Import backup',
          subtitle: 'Replace your data with a backup file',
          onTap: _busy ? null : _import,
        ),
      ],
    );
  }
}
