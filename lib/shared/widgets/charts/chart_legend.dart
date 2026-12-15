import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import 'chart_series.dart';

/// A color swatch and a name for each series, wrapping onto more lines as
/// needed. A dashed series gets a dashed swatch, so the two lines of the
/// savings chart differ by more than color.
class ChartLegend extends StatelessWidget {
  const ChartLegend({required this.series, super.key});

  final List<ChartSeries> series;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        for (final s in series)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Swatch(color: s.color, dashed: s.dashed),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  s.name,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    const size = AppChartSize.swatch;
    if (!dashed) {
      return const SizedBox.square(dimension: size).withColor(color);
    }
    // Two short dashes.
    const dash = (size - AppSpacing.xs / 2) / 2;
    return SizedBox(
      width: size,
      height: size,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(
            width: dash,
            height: AppStroke.chartLine,
          ).withColor(color),
          const SizedBox(
            width: dash,
            height: AppStroke.chartLine,
          ).withColor(color),
        ],
      ),
    );
  }
}

extension on SizedBox {
  Widget withColor(Color color) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: AppRadius.fullAll),
    child: this,
  );
}
