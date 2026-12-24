import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../backup/presentation/providers/backup_flow_provider.dart';
import '../../../backup/presentation/widgets/restore_preview_sheet.dart';

/// "I already have a backup": the way back after a lost or reset phone.
/// Shown on tour page 1 and on the name step (Skip jumps past page 1). A
/// good backup is restored and the router opens the app by itself (the
/// settings then say onboarding is done). A bad one shows why here, and
/// the user stays where they are.
class RestoreBackupButton extends ConsumerWidget {
  const RestoreBackupButton({super.key});

  static const String label = 'I already have a backup';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(backupFlowProvider);
    final busy = flow.busy != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (flow.error case final error?) ...[
          WarningBanner(message: error),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppButton(
          label: label,
          variant: AppButtonVariant.text,
          isLoading: flow.busy == BackupTask.restore,
          onPressed: busy
              ? null
              : () => RestorePreviewSheet.pickAndOpen(
                  context,
                  ref,
                  offerBackupFirst: false,
                ),
          expand: true,
          // Wraps at large text instead of being cut off.
          labelMaxLines: 3,
        ),
      ],
    );
  }
}
