import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/domain.dart';
import 'chart_axis.dart';
import 'chart_parts.dart';

/// Savings so far (soft area) against the savings goal so far (dashed).
class SavingsChart extends StatelessWidget {
  const SavingsChart({super.key, required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final months = summary.months;
    final last = months.last;
    final axis = niceAxis(
      last.cumulativeSavings > last.cumulativeSavingsGoal
          ? last.cumulativeSavings
          : last.cumulativeSavingsGoal,
    );
    List<FlSpot> spots(int Function(MonthTotals m) value) => [
      for (var i = 0; i < months.length; i++)
        FlSpot(i.toDouble(), ChartParts.pesos(value(months[i]))),
    ];

    return LineChart(
      LineChartData(
        // A little room either side so the first and last dots aren't cut.
        minX: -0.3,
        maxX: months.length - 1 + 0.3,
        minY: 0,
        maxY: axis.maxY,
        gridData: ChartParts.grid(axis),
        borderData: ChartParts.noBorder,
        titlesData: ChartParts.titles(
          axis,
          scaler: MediaQuery.textScalerOf(context),
          bottom: (x) => x >= 0 && x < months.length
              ? Formatters.shortMonth(months[x].month)
              : '',
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: ChartParts.tooltipColor,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touched) => [
              for (final spot in touched)
                LineTooltipItem(
                  '${spot.barIndex == 0 ? 'Saved' : 'Goal'} '
                  '${Formatters.currency((spot.y * 100).round())}',
                  ChartParts.tooltipStyle,
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots((m) => m.cumulativeSavings),
            color: AppColors.savings,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.savings.withValues(alpha: 0.15),
            ),
          ),
          LineChartBarData(
            spots: spots((m) => m.cumulativeSavingsGoal),
            color: AppColors.mutedText,
            barWidth: 2,
            dashArray: const [6, 4],
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
