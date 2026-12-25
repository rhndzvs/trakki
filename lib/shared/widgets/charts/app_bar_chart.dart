import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import 'chart_series.dart';
import 'chart_style.dart';

enum AppBarChartMode {
  /// One bar per series, side by side in each group.
  grouped,

  /// One bar per group, the series stacked on top of each other.
  stacked,
}

/// A bar chart of Money values (DESIGN.md section 12). Data only: it never
/// reads providers. No animation (section 13). Scrolls sideways inside its
/// own box when there are more than 8 groups.
class AppBarChart extends StatelessWidget {
  const AppBarChart({
    required this.xLabels,
    required this.series,
    required this.formatter,
    required this.semanticLabel,
    super.key,
    this.mode = AppBarChartMode.grouped,
  });

  /// One per group. Every series has one value per label.
  final List<String> xLabels;
  final List<ChartSeries> series;
  final MoneyFormatter formatter;

  /// What a screen reader hears instead of the chart.
  final String semanticLabel;
  final AppBarChartMode mode;

  Money _valueAt(ChartSeries s, int i) =>
      i < s.values.length ? s.values[i] : Money.zero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final groups = xLabels.length;
    final scale = ChartScale.forValues([
      for (var i = 0; i < groups; i++)
        if (mode == AppBarChartMode.stacked)
          series.fold(Money.zero, (sum, s) => sum + _valueAt(s, i))
        else
          for (final s in series) _valueAt(s, i),
    ]);

    final axisWidth = ChartStyle.axisWidth(
      context,
      scale: scale,
      formatter: formatter,
    );

    final chart = BarChart(
      BarChartData(
        minY: 0,
        maxY: scale.maxY,
        alignment: BarChartAlignment.spaceAround,
        groupsSpace: AppChartSize.barGap,
        borderData: ChartStyle.border,
        gridData: ChartStyle.grid(colors, scale),
        titlesData: ChartStyle.titles(
          colors,
          axisWidth: axisWidth,
          scale: scale,
          formatter: formatter,
          xLabels: xLabels,
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => ChartStyle.tooltipColor(colors),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(
                  _tooltip(group.x, rodIndex),
                  ChartStyle.tooltipText(colors),
                ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < groups; i++)
            BarChartGroupData(
              x: i,
              barsSpace: AppChartSize.barGap,
              barRods: mode == AppBarChartMode.stacked
                  ? [_stackedRod(i)]
                  : [
                      for (final s in series)
                        BarChartRodData(
                          toY: ChartScale.plotY(_valueAt(s, i)),
                          color: s.color,
                          width: AppChartSize.barWidth,
                          borderRadius: BorderRadius.zero,
                        ),
                    ],
            ),
        ],
      ),
      duration: Duration.zero,
    );

    return ChartStyle.describe(
      summary: semanticLabel,
      chart: ChartStyle.frame(
        groups: groups,
        axisWidth: axisWidth,
        chart: chart,
      ),
    );
  }

  BarChartRodData _stackedRod(int i) {
    var bottom = Money.zero;
    final items = <BarChartRodStackItem>[];
    for (final s in series) {
      final value = _valueAt(s, i);
      if (value.isZero) {
        continue;
      }
      final top = bottom + value;
      items.add(
        BarChartRodStackItem(
          ChartScale.plotY(bottom),
          ChartScale.plotY(top),
          s.color,
        ),
      );
      bottom = top;
    }
    return BarChartRodData(
      toY: ChartScale.plotY(bottom),
      rodStackItems: items,
      color: items.isEmpty ? null : items.last.color,
      width: AppChartSize.barWidth,
      borderRadius: BorderRadius.zero,
    );
  }

  /// Exact amounts, formatted from Money: one line per series in the group.
  String _tooltip(int group, int rodIndex) {
    final label = group < xLabels.length ? xLabels[group] : '';
    if (mode == AppBarChartMode.grouped) {
      final s = series[rodIndex];
      return '$label\n${s.name}: ${formatter.format(_valueAt(s, group))}';
    }
    return [
      label,
      for (final s in series)
        if (!_valueAt(s, group).isZero)
          '${s.name}: ${formatter.format(_valueAt(s, group))}',
    ].join('\n');
  }
}
