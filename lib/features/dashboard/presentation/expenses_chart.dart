import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/domain.dart';
import 'chart_axis.dart';
import 'chart_parts.dart';

/// Monthly spending, stacked Commute / Wants / Family Support.
class ExpensesChart extends StatelessWidget {
  const ExpensesChart({super.key, required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final months = summary.months;
    final axis = niceAxis(
      months.map((m) => m.expenses).reduce((a, b) => a > b ? a : b),
    );
    return BarChart(
      BarChartData(
        maxY: axis.maxY,
        gridData: ChartParts.grid(axis),
        borderData: ChartParts.noBorder,
        titlesData: ChartParts.titles(
          axis,
          scaler: MediaQuery.textScalerOf(context),
          bottom: (x) => Formatters.shortMonth(months[x].month),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: ChartParts.tooltipColor,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            maxContentWidth: 200,
            getTooltipItem: (group, _, _, _) {
              final m = months[group.x];
              return BarTooltipItem(
                '${Formatters.shortMonth(m.month)}: '
                '${Formatters.currency(m.expenses)}\n'
                'Commute ${Formatters.currency(m.commute)}\n'
                'Wants ${Formatters.currency(m.wants)}\n'
                'Family Support ${Formatters.currency(m.family)}',
                ChartParts.tooltipStyle,
                textAlign: TextAlign.left,
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < months.length; i++) _group(i, months[i]),
        ],
      ),
    );
  }

  BarChartGroupData _group(int x, MonthTotals m) {
    final commute = ChartParts.pesos(m.commute);
    final wants = commute + ChartParts.pesos(m.wants);
    final total = wants + ChartParts.pesos(m.family);
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: total,
          width: 18,
          color: Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          rodStackItems: [
            BarChartRodStackItem(0, commute, AppColors.commute),
            BarChartRodStackItem(commute, wants, AppColors.wants),
            BarChartRodStackItem(wants, total, AppColors.familySupport),
          ],
        ),
      ],
    );
  }
}
