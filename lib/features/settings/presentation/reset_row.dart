import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../domain/plan/plan_domain.dart';
import 'backup_messages.dart';
import 'confirm_dialog.dart';
import 'settings_row.dart';

/// A settings row that deletes everything after a confirmation. The router then opens Setup.
class ResetRow extends ConsumerWidget {
  const ResetRow({super.key});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    // Read fresh from the database: providers for screens that are not on
    // show can be paused, so their counts may be out of date.
    PlanSnapshot? current;
    try {
      current = await ref.read(planBackupRepositoryProvider).read();
    } catch (_) {
      // Still ask; the message then just leaves out the counts.
    }
    if (!context.mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: BackupMessages.resetTitle,
      message: BackupMessages.resetConfirm(
        months: current?.months.length,
        entries: current?.entries.length,
      ),
      confirmLabel: BackupMessages.resetAction,
    );
    if (!confirmed) return;
    try {
      await ref.read(planBackupRepositoryProvider).deleteAll();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(BackupMessages.resetFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsRow(
      icon: Icons.delete_forever_rounded,
      title: 'Reset all data',
      subtitle: 'Delete everything and start setup again',
      destructive: true,
      onTap: () => _reset(context, ref),
    );
  }
}
