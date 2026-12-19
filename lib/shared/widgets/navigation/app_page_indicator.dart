import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';

/// Dots for a set of swipeable pages. The current page is a wider pill in
/// `primary`, the others are dots in `primarySoft`, so the current page is
/// shown by shape as well as color. Announced as "Page 2 of 3".
class AppPageIndicator extends StatelessWidget {
  const AppPageIndicator({
    required this.current,
    required this.count,
    super.key,
  });

  /// Zero-based.
  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.durationFor(context);
    return Semantics(
      label: 'Page ${current + 1} of $count',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: duration,
                curve: AppMotion.curve,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                width: i == current
                    ? AppSpacing.pageDotActive
                    : AppSpacing.pageDot,
                height: AppSpacing.pageDot,
                decoration: BoxDecoration(
                  color: i == current
                      ? AppColors.primary
                      : AppColors.primarySoft,
                  borderRadius: AppRadius.fullAll,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
