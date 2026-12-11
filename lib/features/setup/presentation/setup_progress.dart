import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// The setup header: a back arrow, then "Step 2 of 5" over a bar that fills
/// as the user moves through setup.
class SetupProgress extends StatelessWidget {
  const SetupProgress({
    super.key,
    required this.step,
    required this.count,
    required this.onBack,
  });

  /// Zero-based.
  final int step;
  final int count;

  /// Null disables the arrow (while saving).
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final label = 'Step ${step + 1} of $count';
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          constraints: const BoxConstraints.tightFor(
            width: AppSpacing.minTapTarget,
            height: AppSpacing.minTapTarget,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Semantics(
            label: label,
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelOnPage),
                const SizedBox(height: AppSpacing.sm),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: (step + 1) / count),
                  duration: AppMotion.of(context, AppMotion.step),
                  curve: AppMotion.curve,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: AppSpacing.sm,
                    color: AppColors.primary,
                    backgroundColor: AppColors.calculatedTint,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
