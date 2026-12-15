import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Onboarding progress: one dot per step, the current one wider. Steps
/// already done stay filled, so progress is shown by shape and fill, not
/// only color.
class StepDots extends StatelessWidget {
  const StepDots({required this.current, required this.count, super.key});

  /// Zero-based.
  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${current + 1} of $count',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                width: i == current ? AppSpacing.xl : AppSpacing.sm,
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  color: i <= current ? AppColors.primary : AppColors.surface2,
                  borderRadius: AppRadius.fullAll,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
