import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/currencies.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/cards/choice_tile.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/inputs/profile_name_field.dart';
import '../providers/onboarding_controller.dart';
import 'step_heading.dart';

class BasicsStep extends ConsumerWidget {
  const BasicsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
          title: 'The basics',
          intro: 'You can change these later.',
        ),
        ProfileNameField(
          label: 'Your name (optional)',
          value: state.profileName,
          onChanged: controller.setProfileName,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionHeader(title: 'Currency'),
        const SizedBox(height: AppSpacing.md),
        for (final currency in Currencies.all) ...[
          ChoiceTile(
            title: '${currency.symbol}  ${currency.name}',
            description: currency.code,
            selected: state.currencyCode == currency.code,
            onTap: () => controller.selectCurrency(currency.code),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionHeader(title: 'Your budget month starts on'),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Pick the day each budget month begins, like your payday. Most '
          'people use the 1st.',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        _StartDayStepper(
          day: state.periodStartDay,
          onChange: controller.changeStartDay,
        ),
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
