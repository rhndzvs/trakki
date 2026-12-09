import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'chart_axis.dart';

/// Shared chart styling: faint gridlines, compact peso y-axis, no border.
abstract final class ChartParts {
  static FlGridData grid(ChartAxis axis) => FlGridData(
    drawVerticalLine: false,
    horizontalInterval: axis.interval,
    getDrawingHorizontalLine: (_) =>
        FlLine(color: AppColors.outline.withValues(alpha: 0.5), strokeWidth: 1),
  );

  static FlBorderData get noBorder => FlBorderData(show: false);

  /// Compact peso labels on the left, nothing on top or right, and
  /// [bottom] labels for each x value.
  static FlTitlesData titles(
    ChartAxis axis, {
    required String Function(int x) bottom,
    double bottomSize = 28,
  }) => FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        interval: axis.interval,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          child: Text(
            Formatters.compactPeso((value * 100).round()),
            style: AppTextStyles.caption,
          ),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: bottomSize,
        interval: 1,
        minIncluded: false,
        maxIncluded: false,
        // Only whole x values are real months or categories; padding at the
        // chart edges would otherwise repeat the nearest label.
        getTitlesWidget: (value, meta) => value != value.roundToDouble()
            ? const SizedBox.shrink()
            : SideTitleWidget(
                meta: meta,
                child: Text(
                  bottom(value.toInt()),
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ),
      ),
    ),
  );

  static const tooltipStyle = TextStyle(
    fontFamily: AppTextStyles.fontFamily,
    color: Colors.white,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static Color tooltipColor(Object _) => AppColors.text;

  /// Centavos to the pesos the charts plot.
  static double pesos(int centavos) => centavos / 100;
}
