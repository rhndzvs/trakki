import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../backup/presentation/backup_messages.dart';
import '../../../backup/presentation/providers/backup_flow_provider.dart';
import '../../../backup/presentation/widgets/restore_preview_sheet.dart';

/// Settings, Data: back up, restore, and export transactions (DESIGN.md
/// section 10).
class DataSection extends ConsumerWidget {
  const DataSection({super.key});

  Future<void> _share(
    BuildContext context,
    Future<String?> Function() task,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await task();
    if (message != null) {
      AppSnackbar.showOn(messenger, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(backupFlowProvider);
    final controller = ref.read(backupFlowProvider.notifier);
    Widget trailing(BackupTask task) => flow.busy == task
        ? const SizedBox.square(
            dimension: AppIconSize.inline,
            child: CircularProgressIndicator(
              strokeWidth: AppStroke.thin,
              semanticsLabel: 'Working',
            ),
          )
        : const AppIcon(
            AppIcons.caretRight,
            size: AppIconSize.inline,
            color: AppColors.textSecondary,
          );
    // Taps are ignored while a task runs, so two share sheets never open.
    VoidCallback? whenIdle(VoidCallback action) =>
        flow.busy == null ? action : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionHeader(title: 'Data'),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              AppListTile(
                leading: const AppIcon(AppIcons.uploadSimple),
                title: 'Back up data',
                trailing: trailing(BackupTask.backup),
                onTap: whenIdle(() => _share(context, controller.backUp)),
              ),
              AppListTile(
                leading: const AppIcon(AppIcons.downloadSimple),
                title: 'Restore from backup',
                trailing: trailing(BackupTask.restore),
                onTap: whenIdle(
                  () => RestorePreviewSheet.pickAndOpen(
                    context,
                    ref,
                    offerBackupFirst: true,
                  ),
                ),
              ),
              AppListTile(
                leading: const AppIcon(AppIcons.fileCsv),
                title: 'Export transactions (CSV)',
                trailing: trailing(BackupTask.csv),
                onTap: whenIdle(() => _share(context, controller.exportCsv)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          BackupMessages.unencrypted,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (flow.error case final error?) ...[
          const SizedBox(height: AppSpacing.md),
          WarningBanner(message: error),
        ],
      ],
    );
  }
}
