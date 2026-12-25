import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/validators/profile_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';

/// The buttons pinned under each setup step: the main one, and Skip under it
/// on the name step, the only optional one.
class OnboardingActions extends ConsumerWidget {
  const OnboardingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    switch (state.step) {
      case OnboardingStep.profileName:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: 'Continue',
              onPressed: ProfileValidator.isTooLong(state.profileName)
                  ? null
                  : controller.next,
              expand: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Skip',
              variant: AppButtonVariant.text,
              onPressed: controller.skipName,
              expand: true,
            ),
          ],
        );
      case OnboardingStep.income:
        return AppButton(
          label: 'Start tracking',
          onPressed: controller.finish,
          isLoading: state.isSubmitting,
          expand: true,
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
