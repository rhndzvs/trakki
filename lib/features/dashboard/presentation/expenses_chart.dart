import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/category_colors.dart';
import '../../../domain/plan/plan_domain.dart';
import 'chart_axis.dart';
import 'chart_descriptions.dart';
import 'chart_parts.dart';

/// Monthly spending, one stack per category except Savings, in the plan's
/// order.
class ExpensesChart extends StatelessWidget {
  const ExpensesChart({super.key, required this.summary});

  final PlanSummary summary;

  @override
  Widget build(BuildContext context) {
    final months = summary.months;
    final cats = ChartDescriptions.spendingCategories(summary);
    final axis = niceAxis(
      months.map((m) => m.spent).reduce((a, b) => a > b ? a : b),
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
            maxContentWidth: 200,
            getTooltipItem: (group, _, _, _) {
              final m = months[group.x];
              return BarTooltipItem(
                '${Formatters.shortMonth(m.month.firstDay)}: '
                '${Formatters.currency(m.spent)}\n'
                '${cats.map((c) => '${c.name} ${Formatters.currency(m.spentByCategory[c.id] ?? 0)}').join('\n')}',
                ChartParts.tooltipStyle,
                textAlign: TextAlign.left,
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < months.length; i++) _group(i, months[i], cats),
        ],
      ),
    );
  }

  BarChartGroupData _group(int x, PlanMonthTotals m, List<Category> cats) {
    final stack = <BarChartRodStackItem>[];
    var top = 0.0;
    for (final c in cats) {
      final next = top + ChartParts.pesos(m.spentByCategory[c.id] ?? 0);
      stack.add(BarChartRodStackItem(top, next, c.color));
      top = next;
    }
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: top,
          width: 18,
          color: Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          rodStackItems: stack,
        ),
      ],
    );
  }
}
