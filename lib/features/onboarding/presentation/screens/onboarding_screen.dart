import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import '../widgets/basics_step.dart';
import '../widgets/income_step.dart';
import '../widgets/onboarding_actions.dart';
import '../widgets/step_dots.dart';
import '../widgets/template_step.dart';
import '../widgets/welcome_step.dart';

/// First-run setup: welcome, basics, template, and optional income. When it
/// finishes, the router sees `onboardingDone` and opens the app.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static Widget _stepBody(OnboardingStep step) => switch (step) {
    OnboardingStep.welcome => const WelcomeStep(),
    OnboardingStep.basics => const BasicsStep(),
    OnboardingStep.template => const TemplateStep(),
    OnboardingStep.income => const IncomeStep(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(onboardingControllerProvider.select((s) => s.step));
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isFirst = step == OnboardingStep.welcome;

    // The system back gesture steps back through the flow instead of
    // closing the app, until the first step.
    return PopScope(
      canPop: isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          controller.back();
        }
      },
      child: AppScaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: AppSpacing.minTouchTarget,
                  child: isFirst
                      ? null
                      : AppIconButton(
                          icon: AppIcons.caretLeft,
                          semanticLabel: 'Back',
                          onPressed: controller.back,
                        ),
                ),
                Expanded(
                  child: StepDots(
                    current: step.index,
                    count: OnboardingStep.values.length,
                  ),
                ),
                const SizedBox.square(dimension: AppSpacing.minTouchTarget),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: KeyedSubtree(
                  key: ValueKey(step),
                  child: _stepBody(step),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.lg),
              child: OnboardingActions(),
            ),
          ],
        ),
      ),
    );
  }
}
