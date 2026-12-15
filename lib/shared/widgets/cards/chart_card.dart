import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import 'app_card.dart';

/// A titled card that holds a chart (DESIGN.md section 8). Built on
/// [AppCard]. When [empty] is given it is shown instead of the chart and
/// the legend, so every chart has its own empty state.
class ChartCard extends StatelessWidget {
  const ChartCard({
    required this.title,
    required this.chart,
    super.key,
    this.subtitle,
    this.legend,
    this.empty,
  });

  final String title;
  final String? subtitle;
  final Widget chart;
  final Widget? legend;

  /// Shown in place of [chart] and [legend] when there is nothing to plot.
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.title),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (empty != null)
            empty!
          else ...[
            chart,
            if (legend != null) ...[
              const SizedBox(height: AppSpacing.md),
              legend!,
            ],
          ],
        ],
      ),
    );
  }
}
