import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/validators/profile_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../backup/presentation/providers/backup_flow_provider.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import 'restore_backup_button.dart';

/// The buttons pinned under each setup step.
class OnboardingActions extends ConsumerWidget {
  const OnboardingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    if (state.step == OnboardingStep.basics) {
      // Skip jumps past tour page 1, so the backup way back is here too.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: 'Continue',
            onPressed: ProfileValidator.isTooLong(state.profileName)
                ? null
                : () {
                    ref.read(backupFlowProvider.notifier).clearError();
                    controller.next();
                  },
            expand: true,
          ),
          const SizedBox(height: AppSpacing.xs),
          const RestoreBackupButton(),
        ],
      );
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
