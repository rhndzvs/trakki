import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/validators/profile_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../backup/presentation/providers/backup_flow_provider.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';

/// The buttons pinned under each setup step: the main one, and Skip on the
/// optional steps (name and income).
class OnboardingActions extends ConsumerWidget {
  const OnboardingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    switch (state.step) {
      case OnboardingStep.profileName:
        void leave(VoidCallback action) {
          ref.read(backupFlowProvider.notifier).clearError();
          action();
        }

        return _MainAndSkip(
          main: AppButton(
            label: 'Continue',
            onPressed: ProfileValidator.isTooLong(state.profileName)
                ? null
                : () => leave(controller.next),
            expand: true,
          ),
          onSkip: () => leave(controller.skipName),
        );
      case OnboardingStep.income:
        return _MainAndSkip(
          main: AppButton(
            label: 'Start tracking',
            onPressed: controller.finish,
            isLoading: state.isSubmitting,
            expand: true,
          ),
          onSkip: state.isSubmitting
              ? null
              : () => controller.finish(skipIncome: true),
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

class _MainAndSkip extends StatelessWidget {
  const _MainAndSkip({required this.main, required this.onSkip});

  final Widget main;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      main,
      const SizedBox(height: AppSpacing.xs),
      AppButton(
        label: 'Skip',
        variant: AppButtonVariant.text,
        onPressed: onSkip,
        expand: true,
      ),
    ],
  );
}
