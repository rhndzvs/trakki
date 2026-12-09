import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_card.dart';
import '../../../data/backup/backup_codec.dart';
import '../../../domain/domain.dart';
import '../providers/backup_providers.dart';
import 'backup_messages.dart';
import 'confirm_dialog.dart';

/// Export all data to a JSON file, or restore it from one.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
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
    final now = DateTime.now();
    final fileName = BackupMessages.fileName(now);
    try {
      final snapshot = await ref.read(backupRepositoryProvider).read();
      if (snapshot == null) throw StateError('Nothing to back up');
      final json = BackupCodec.encode(snapshot, exportedAt: now);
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

    final BackupSnapshot backup;
    try {
      backup = BackupCodec.decodeBytes(bytes);
    } on BackupException catch (e) {
      if (!mounted) return;
      return showMessageDialog(
        context,
        title: BackupMessages.importFailedTitle,
        message: BackupMessages.problem(e.problem),
      );
    }

    // Read fresh from the database: providers for screens that are not on
    // show can be paused, so their counts may be out of date.
    final BackupSnapshot? current;
    try {
      current = await ref.read(backupRepositoryProvider).read();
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
        currentEntries: current?.entryCount ?? 0,
      ),
      confirmLabel: BackupMessages.importConfirmAction,
    );
    if (!confirmed) return;

    try {
      await ref.read(backupRepositoryProvider).replaceAll(backup);
      _tell(BackupMessages.imported);
    } catch (_) {
      _tell(BackupMessages.importSaveFailed);
    }
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Backup',
      subtitle:
          'Save a copy of all your data to a file, or restore one. The file '
          'stays where you save it; Trakki never uploads it.',
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : _export,
          icon: const Icon(Icons.download_rounded),
          label: const Text('Export backup'),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _import,
          icon: const Icon(Icons.upload_rounded),
          label: const Text('Import backup'),
        ),
      ],
    );
  }
}
