import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../providers/onboarding_controller.dart';
import 'step_heading.dart';

class StartDayStep extends ConsumerWidget {
  const StartDayStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(
      onboardingControllerProvider.select((s) => s.periodStartDay),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
          title: 'When does your budget month start?',
          hint: 'Pick the day each budget month begins, like your payday.',
        ),
        _StartDayStepper(day: day, onChange: controller.changeStartDay),
      ],
    );
  }
}

class _StartDayStepper extends StatelessWidget {
  const _StartDayStepper({required this.day, required this.onChange});

  final int day;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.minus,
          semanticLabel: 'Earlier day',
          tonal: true,
          onPressed: day > AppSettings.minPeriodStartDay
              ? () => onChange(-1)
              : null,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              'Day $day',
              style: AppTextStyles.headline,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        AppIconButton(
          icon: AppIcons.plus,
          semanticLabel: 'Later day',
          tonal: true,
          onPressed: day < AppSettings.maxPeriodStartDay
              ? () => onChange(1)
              : null,
        ),
      ],
    );
  }
}
