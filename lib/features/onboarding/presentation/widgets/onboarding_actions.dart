import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../backup/presentation/providers/backup_flow_provider.dart';
import '../../../backup/presentation/widgets/restore_preview_sheet.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';

/// The buttons pinned under each step.
class OnboardingActions extends ConsumerWidget {
  const OnboardingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    if (state.isFirstStep) {
      return _WelcomeActions(onGetStarted: controller.next);
    }
    if (state.step != OnboardingStep.income) {
      return AppButton(
        label: 'Continue',
        onPressed: controller.next,
        expand: true,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.submitFailed) ...[
          const WarningBanner(
            message:
                "We couldn't finish setting up, and nothing was saved. "
                'Please try again.',
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(
          label: 'Start tracking',
          onPressed: controller.finish,
          isLoading: state.isSubmitting,
          expand: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: 'Skip for now',
          variant: AppButtonVariant.text,
          onPressed: state.isSubmitting
              ? null
              : () => controller.finish(skipIncome: true),
          expand: true,
        ),
      ],
    );
  }
}

/// "Get started", and "I already have a backup": the way back after a lost
/// or reset phone. A good backup is restored and the router opens the app
/// by itself (the settings then say onboarding is done). A bad one shows
/// why here, and the user stays on Welcome.
class _WelcomeActions extends ConsumerWidget {
  const _WelcomeActions({required this.onGetStarted});

  final VoidCallback onGetStarted;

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
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(
          label: 'Get started',
          onPressed: busy
              ? null
              : () {
                  ref.read(backupFlowProvider.notifier).clearError();
                  onGetStarted();
                },
          expand: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: 'I already have a backup',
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
        ),
      ],
    );
  }
}
