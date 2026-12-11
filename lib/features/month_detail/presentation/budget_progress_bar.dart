import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../domain/plan/plan_domain.dart';

/// How much of a category's budget is used. Category color while fine,
/// warning color near the limit, error color over it, with an icon and a
/// text line so color is never the only signal.
class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({super.key, required this.data});

  final CategoryResult data;

  @override
  Widget build(BuildContext context) {
    final remaining = Formatters.currency(data.remaining.abs());
    final (Color color, IconData? icon, String text) = switch (data.status) {
      BudgetStatus.overBudget => (
        AppColors.error,
        Icons.error_rounded,
        '$remaining over',
      ),
      BudgetStatus.nearLimit => (
        AppColors.warning,
        Icons.warning_amber_rounded,
        '$remaining left · near limit',
      ),
      BudgetStatus.onTrack => (data.category.color, null, '$remaining left'),
      BudgetStatus.goalReached => (
        AppColors.success,
        Icons.check_circle_rounded,
        data.remaining < 0 ? 'Goal reached · $remaining extra' : 'Goal reached',
      ),
      BudgetStatus.belowGoal => (data.category.color, null, '$remaining to go'),
    };
    final fraction = data.budget <= 0
        ? (data.actual > 0 ? 1.0 : 0.0)
        : (data.actual / data.budget).clamp(0.0, 1.0);

    return Semantics(
      label:
          '${data.category.name}: ${Formatters.currency(data.actual)} of '
          '${Formatters.currency(data.budget)}. $text.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              color: color,
              backgroundColor: AppColors.calculatedTint,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: color),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
