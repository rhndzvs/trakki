import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import '../widgets/accounts_step.dart';
import '../widgets/currency_step.dart';
import '../widgets/income_step.dart';
import '../widgets/name_step.dart';
import '../widgets/onboarding_actions.dart';
import '../widgets/setup_progress.dart';
import '../widgets/start_day_step.dart';
import '../widgets/template_step.dart';
import '../widgets/tour/intro_tour.dart';
import '../widgets/tour/tour_setup_fade.dart';

/// First run: the intro tour, then six setup steps with one question each.
/// When it finishes, the router sees `onboardingDone` and opens
/// `AllSetScreen`, then Home.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static Widget _stepBody(OnboardingStep step) => switch (step) {
    OnboardingStep.tour => const IntroTour(),
    OnboardingStep.profileName => const NameStep(),
    OnboardingStep.currency => const CurrencyStep(),
    OnboardingStep.startDay => const StartDayStep(),
    OnboardingStep.template => const TemplateStep(),
    OnboardingStep.accounts => const AccountsStep(),
    OnboardingStep.income => const IncomeStep(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(onboardingControllerProvider.select((s) => s.step));
    final isFirst = ref.watch(
      onboardingControllerProvider.select((s) => s.isFirstStep),
    );
    final onLastTourPage = ref.watch(
      onboardingControllerProvider.select(
        (s) => s.tourPage == OnboardingState.tourPageCount - 1,
      ),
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
        // The tour pads each page itself, so swipes run edge to edge. A setup
        // step pads its parts, so the back button can reach the screen edge.
        padding: EdgeInsets.zero,
        body: TourSetupFade(
          showTour: isTour,
          fromLastPage: onLastTourPage,
          tour: const IntroTour(),
          setup: _SetupStep(step: step),
        ),
      ),
    );
  }
}

/// One setup step, under the back button and the step progress. Only the
/// step scrolls; what is above and below it stays in place.
class _SetupStep extends ConsumerWidget {
  const _SetupStep({required this.step});

  final OnboardingStep step;

  static const EdgeInsets _sides = EdgeInsets.symmetric(
    horizontal: AppSpacing.screenPadding,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox.square(
            dimension: AppSpacing.minTouchTarget,
            child: AppIconButton(
              icon: AppIcons.caretLeft,
              semanticLabel: 'Back',
              // The button starts at the screen edge, so all of it can be
              // tapped, and the arrow's line starts where the text does.
              iconStart: AppSpacing.screenPadding - AppIconSize.caretInset,
              onPressed: controller.back,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Padding(
          padding: _sides,
          child: SetupProgress(
            current: OnboardingStep.setupSteps.indexOf(step),
            count: OnboardingStep.setupSteps.length,
          ),
        ),
        // Fixed, so scrolled content never touches the bar. With the scroll
        // view's top padding, the question starts xl below the bar.
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: SingleChildScrollView(
            // A new scroll view per step, so each one starts at the top.
            key: ValueKey(step),
            padding: _sides.copyWith(top: AppSpacing.lg, bottom: AppSpacing.xl),
            child: OnboardingScreen._stepBody(step),
          ),
        ),
        Padding(
          padding: _sides.copyWith(bottom: AppSpacing.lg),
          child: const OnboardingActions(),
        ),
      ],
    );
  }
}
