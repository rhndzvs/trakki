import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/budget_period.dart';
import '../providers/onboarding_controller.dart';
import 'budget_month_preview.dart';
import 'start_day_grid.dart';
import 'step_heading.dart';

/// Picks the day each budget month starts on, and shows the month it gives.
class StartDayStep extends ConsumerWidget {
  const StartDayStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(
      onboardingControllerProvider.select((s) => s.periodStartDay),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    final today = DateOnly.today(ref.watch(clockProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
          title: 'When does your budget month start?',
          hint: 'Your budget resets on this day, like payday.',
        ),
        StartDayGrid(selected: day, onChanged: controller.setStartDay),
        const SizedBox(height: AppSpacing.sectionGap),
        BudgetMonthPreview(period: BudgetPeriod.containing(today, day)),
      ],
    );
  }
}
