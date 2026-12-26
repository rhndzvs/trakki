import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/validators/profile_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import 'accounts_step.dart';

/// The buttons pinned under each setup step: the main one, with the total
/// above it on the accounts step, and "I'll add it later" under it on the
/// income step.
class OnboardingActions extends ConsumerWidget {
  const OnboardingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    switch (state.step) {
      case OnboardingStep.profileName:
        return AppButton(
          label: 'Continue',
          onPressed: ProfileValidator.isTooLong(state.profileName)
              ? null
              : controller.next,
          expand: true,
        );
      case OnboardingStep.accounts:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.accounts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const AccountsTotal(),
              const SizedBox(height: AppSpacing.md),
            ],
            AppButton(
              label: 'Continue',
              onPressed: controller.next,
              expand: true,
            ),
          ],
        );
      case OnboardingStep.income:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: 'Start tracking',
              onPressed: controller.finish,
              isLoading: state.isSubmitting,
              expand: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: "I'll add it later",
              variant: AppButtonVariant.text,
              onPressed: state.isSubmitting
                  ? null
                  : controller.finishWithoutIncome,
              expand: true,
            ),
          ],
        );
      case OnboardingStep.tour:
      case OnboardingStep.currency:
      case OnboardingStep.startDay:
      case OnboardingStep.template:
        return AppButton(
          label: 'Continue',
          onPressed: controller.next,
          expand: true,
        );
    }
  }
}
