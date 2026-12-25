import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import 'chart_series.dart';
import 'chart_style.dart';

/// A line chart of Money values (DESIGN.md section 12): one or two series,
/// a series with `dashed` drawn dashed. Data only: it never reads
/// providers. No animation (section 13). Scrolls sideways inside its own
/// box when there are more than 8 points.
class AppLineChart extends StatelessWidget {
  const AppLineChart({
    required this.xLabels,
    required this.series,
    required this.formatter,
    required this.semanticLabel,
    super.key,
  });

  /// One per point. Every series has one value per label.
  final List<String> xLabels;
  final List<ChartSeries> series;
  final MoneyFormatter formatter;

  /// What a screen reader hears instead of the chart.
  final String semanticLabel;

  Money _valueAt(ChartSeries s, int i) =>
      i < s.values.length ? s.values[i] : Money.zero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final points = xLabels.length;
    final scale = ChartScale.forValues([
      for (final s in series)
        for (var i = 0; i < points; i++) _valueAt(s, i),
    ]);
    final axisWidth = ChartStyle.axisWidth(
      context,
      scale: scale,
      formatter: formatter,
    );
    // Half a slot on each side, so one point sits in the middle and the
    // first and last labels are not cut off.
    const edge = 0.5;

    final chart = LineChart(
      LineChartData(
        minX: -edge,
        maxX: points - 1 + edge,
        minY: 0,
        maxY: scale.maxY,
        borderData: ChartStyle.border,
        gridData: ChartStyle.grid(colors, scale),
        titlesData: ChartStyle.titles(
          colors,
          axisWidth: axisWidth,
          scale: scale,
          formatter: formatter,
          xLabels: xLabels,
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => ChartStyle.tooltipColor(colors),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  _tooltip(spot.barIndex, spot.x.round()),
                  ChartStyle.tooltipText(colors),
                ),
            ],
          ),
        ),
        lineBarsData: [
          for (final s in series)
            LineChartBarData(
              spots: [
                for (var i = 0; i < points; i++)
                  FlSpot(i.toDouble(), ChartScale.plotY(_valueAt(s, i))),
              ],
              color: s.color,
              barWidth: AppStroke.chartLine,
              dashArray: s.dashed ? AppChartSize.dash : null,
              isStrokeCapRound: true,
            ),
        ],
      ),
      duration: Duration.zero,
    );

    return ChartStyle.describe(
      summary: semanticLabel,
      chart: ChartStyle.frame(
        groups: points,
        axisWidth: axisWidth,
        chart: chart,
      ),
    );
  }

  /// The exact amount, formatted from Money.
  String _tooltip(int seriesIndex, int point) {
    final s = series[seriesIndex];
    final label = point >= 0 && point < xLabels.length ? xLabels[point] : '';
    return '$label ${s.name}: ${formatter.format(_valueAt(s, point))}';
  }
}
