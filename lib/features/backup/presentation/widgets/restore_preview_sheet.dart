import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/restore_backup.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../backup_messages.dart';
import '../providers/backup_flow_provider.dart';

/// What a picked backup holds, and the button that replaces everything with
/// it (DESIGN.md section 10). Nothing changes until "Replace all data".
class RestorePreviewSheet extends ConsumerStatefulWidget {
  const RestorePreviewSheet({
    required this.picked,
    required this.offerBackupFirst,
    super.key,
  });

  final RestorePicked picked;

  /// Shows "Back up current data first". Off on the Welcome step, where
  /// there is nothing to keep yet.
  final bool offerBackupFirst;

  /// The restore flow for Settings and the Welcome step: the file picker,
  /// the check, then this sheet for a good file. A cancelled picker does
  /// nothing; a bad file leaves its reason in `backupFlowProvider`.
  static Future<void> pickAndOpen(
    BuildContext context,
    WidgetRef ref, {
    required bool offerBackupFirst,
  }) async {
    final picked = await ref.read(backupFlowProvider.notifier).pickBackup();
    if (picked == null || !context.mounted) {
      return;
    }
    await open(context, picked, offerBackupFirst: offerBackupFirst);
  }

  /// Returns true when the backup was restored.
  static Future<bool?> open(
    BuildContext context,
    RestorePicked picked, {
    required bool offerBackupFirst,
  }) {
    // An earlier message (such as "Plan copied") would sit over the
    // sheet's buttons.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    return AppBottomSheet.showBody<bool>(
      context: context,
      builder: (_) => RestorePreviewSheet(
        picked: picked,
        offerBackupFirst: offerBackupFirst,
      ),
    );
  }

  @override
  ConsumerState<RestorePreviewSheet> createState() =>
      _RestorePreviewSheetState();
}

class _RestorePreviewSheetState extends ConsumerState<RestorePreviewSheet> {
  bool _restoring = false;
  bool _failed = false;
  bool _backedUp = false;

  /// Confirmed in the sheet, not with a snackbar: a snackbar would sit over
  /// the "Replace all data" button.
  Future<void> _backUpFirst() async {
    final message = await ref.read(backupFlowProvider.notifier).backUp();
    if (message != null && mounted) {
      setState(() => _backedUp = true);
    }
  }

  Future<void> _restore() async {
    // Looked up before the await: after a restore from Welcome the router
    // replaces the screen under this sheet.
    final restore = ref.read(restoreBackupProvider);
    final epoch = ref.read(dataEpochProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _restoring = true;
      _failed = false;
    });
    try {
      await restore.restore(widget.picked.document);
    } on Object {
      if (mounted) {
        setState(() {
          _restoring = false;
          _failed = true;
        });
      }
      return;
    }
    // Every provider that kept a choice (period, range, filter) starts over.
    epoch.dataReplaced();
    AppSnackbar.showOn(messenger, BackupMessages.restored);
    if (mounted) {
      navigator.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(backupFlowProvider);
    final busy = _restoring || flow.busy != null;
    final preview = widget.picked.preview;
    final madeOn = DateFormatter.day(DateOnly.of(preview.exportedAt.toLocal()));
    return AppSheetBody(
      title: 'Restore backup',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.offerBackupFirst) ...[
            AppButton(
              label: 'Back up current data first',
              variant: AppButtonVariant.tonal,
              isLoading: flow.busy == BackupTask.backup,
              onPressed: busy ? null : _backUpFirst,
              expand: true,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppButton(
            label: 'Replace all data',
            isLoading: _restoring,
            onPressed: busy ? null : _restore,
            expand: true,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Made on $madeOn', style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppSpacing.md),
          CalculatedField.text(
            label: 'Transactions',
            text: '${preview.transactions}',
          ),
          const SizedBox(height: AppSpacing.md),
          CalculatedField.text(
            label: 'Categories',
            text: '${preview.categories}',
          ),
          const SizedBox(height: AppSpacing.md),
          CalculatedField.text(
            label: 'Income sources',
            text: '${preview.incomeSources}',
          ),
          const SizedBox(height: AppSpacing.lg),
          const WarningBanner(message: BackupMessages.replaceWarning),
          if (widget.offerBackupFirst) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              BackupMessages.unencrypted,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (_backedUp) ...[
            const SizedBox(height: AppSpacing.md),
            const Row(
              children: [
                AppIcon(
                  AppIcons.checkCircle,
                  size: AppIconSize.inline,
                  color: AppColors.success,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    BackupMessages.backupReady,
                    style: AppTextStyles.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          if (_failed || flow.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            WarningBanner(
              message: _failed ? BackupMessages.restoreFailed : flow.error!,
            ),
          ],
        ],
      ),
    );
  }
}
