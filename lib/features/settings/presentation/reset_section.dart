import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_card.dart';
import '../../../domain/domain.dart';
import '../providers/backup_providers.dart';
import 'backup_messages.dart';
import 'confirm_dialog.dart';

/// Deletes everything after a confirmation. The router then opens Setup.
class ResetSection extends ConsumerWidget {
  const ResetSection({super.key});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    // Read fresh from the database: providers for screens that are not on
    // show can be paused, so their counts may be out of date.
    BackupSnapshot? current;
    try {
      current = await ref.read(backupRepositoryProvider).read();
    } catch (_) {
      // Still ask; the message then just leaves out the counts.
    }
    if (!context.mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: BackupMessages.resetTitle,
      message: BackupMessages.resetConfirm(
        months: current?.months.length,
        entries: current?.entryCount,
      ),
      confirmLabel: BackupMessages.resetAction,
    );
    if (!confirmed) return;
    try {
      await ref.read(backupRepositoryProvider).deleteAll();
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
    return SectionCard(
      title: 'Start over',
      subtitle:
          'Delete your settings, months and entries from this device and go '
          'back to setup.',
      children: [
        OutlinedButton.icon(
          onPressed: () => _reset(context, ref),
          icon: const Icon(Icons.delete_forever_rounded),
          label: const Text('Reset all data'),
        ),
      ],
    );
  }
}
