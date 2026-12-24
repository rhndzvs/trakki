import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import '../widgets/currency_step.dart';
import '../widgets/income_step.dart';
import '../widgets/name_step.dart';
import '../widgets/onboarding_actions.dart';
import '../widgets/setup_progress.dart';
import '../widgets/start_day_step.dart';
import '../widgets/template_step.dart';
import '../widgets/tour/intro_tour.dart';

/// First run: the intro tour, then five setup steps with one question each.
/// When it finishes, the router sees `onboardingDone` and opens the app.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static Widget _stepBody(OnboardingStep step) => switch (step) {
    OnboardingStep.tour => const IntroTour(),
    OnboardingStep.profileName => const NameStep(),
    OnboardingStep.currency => const CurrencyStep(),
    OnboardingStep.startDay => const StartDayStep(),
    OnboardingStep.template => const TemplateStep(),
    OnboardingStep.income => const IncomeStep(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(onboardingControllerProvider.select((s) => s.step));
    final isFirst = ref.watch(
      onboardingControllerProvider.select((s) => s.isFirstStep),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isTour = step == OnboardingStep.tour;

    // The system back gesture steps back through the tour pages and the
    // steps instead of closing the app, until tour page 1.
    return PopScope(
      canPop: isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          controller.back();
        }
      },
      child: AppScaffold(
        // The tour pads each page itself, so swipes run edge to edge.
        padding: isTour
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        body: isTour ? const IntroTour() : _SetupStep(step: step),
      ),
    );
  }
}

/// One setup step, under the back button and the step progress.
class _SetupStep extends ConsumerWidget {
  const _SetupStep({required this.step});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox.square(
              dimension: AppSpacing.minTouchTarget,
              child: AppIconButton(
                icon: AppIcons.caretLeft,
                semanticLabel: 'Back',
                onPressed: controller.back,
              ),
            ),
            Expanded(
              child: SetupProgress(
                current: OnboardingStep.setupSteps.indexOf(step),
                count: OnboardingStep.setupSteps.length,
              ),
            ),
            const SizedBox.square(dimension: AppSpacing.minTouchTarget),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            // A new scroll view per step, so each one starts at the top.
            key: ValueKey(step),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: OnboardingScreen._stepBody(step),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.lg),
          child: OnboardingActions(),
        ),
      ],
    );
  }
}
