import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';

/// Progress dots for the intro. The current dot is wider, so position never
/// depends on color alone. Screen readers hear "Slide 2 of 3".
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Slide ${current + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: AppMotion.of(context),
              curve: AppMotion.curve,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              width: i == current ? AppSpacing.xl : AppSpacing.sm,
              height: AppSpacing.sm,
              decoration: BoxDecoration(
                color: i == current ? AppColors.primary : AppColors.outline,
                borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
              ),
            ),
        ],
      ),
    );
  }
}
