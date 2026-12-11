import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/plan/plan_domain.dart';
import 'chart_axis.dart';
import 'chart_parts.dart';

/// Monthly allowance as one bar per month.
class AllowanceChart extends StatelessWidget {
  const AllowanceChart({super.key, required this.summary});

  final PlanSummary summary;

  @override
  Widget build(BuildContext context) {
    final months = summary.months;
    final axis = niceAxis(
      months.map((m) => m.income).reduce((a, b) => a > b ? a : b),
    );
    return BarChart(
      BarChartData(
        maxY: axis.maxY,
        gridData: ChartParts.grid(axis),
        borderData: ChartParts.noBorder,
        titlesData: ChartParts.titles(
          axis,
          scaler: MediaQuery.textScalerOf(context),
          bottom: (x) => Formatters.shortMonth(months[x].month.firstDay),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: ChartParts.tooltipColor,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (group, _, _, _) {
              final m = months[group.x];
              return BarTooltipItem(
                '${Formatters.shortMonth(m.month.firstDay)}\n'
                '${Formatters.currency(m.income)}',
                ChartParts.tooltipStyle,
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < months.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: ChartParts.pesos(months[i].income),
                  color: AppColors.primary,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
