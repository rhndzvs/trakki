import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/category_colors.dart';
import '../../../domain/plan/plan_domain.dart';
import 'chart_axis.dart';
import 'chart_parts.dart';

/// Whole-internship budget (light bar) next to actual (solid bar) for each
/// category.
class BudgetVsActualChart extends StatelessWidget {
  const BudgetVsActualChart({super.key, required this.summary});

  final PlanSummary summary;

  /// Budget bars use the category color at this opacity.
  static const budgetAlpha = 0.35;

  @override
  Widget build(BuildContext context) {
    final cats = summary.categories;
    final axis = niceAxis(
      cats.expand((c) => [c.budget, c.actual]).reduce((a, b) => a > b ? a : b),
    );
    return BarChart(
      BarChartData(
        maxY: axis.maxY,
        gridData: ChartParts.grid(axis),
        borderData: ChartParts.noBorder,
        titlesData: ChartParts.titles(
          axis,
          scaler: MediaQuery.textScalerOf(context),
          bottomSize: 44,
          // Two lines so "Family Support" keeps its full name.
          bottom: (x) => cats[x].category.name.replaceFirst(' ', '\n'),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: ChartParts.tooltipColor,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            maxContentWidth: 200,
            getTooltipItem: (group, _, _, rodIndex) {
              final c = cats[group.x];
              return BarTooltipItem(
                '${c.category.name}\n'
                '${rodIndex == 0 ? 'Budget' : 'Actual'} '
                '${Formatters.currency(rodIndex == 0 ? c.budget : c.actual)}',
                ChartParts.tooltipStyle,
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < cats.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 4,
              barRods: [
                _rod(
                  cats[i].budget,
                  cats[i].category.color.withValues(alpha: budgetAlpha),
                ),
                _rod(cats[i].actual, cats[i].category.color),
              ],
            ),
        ],
      ),
    );
  }

  BarChartRodData _rod(int centavos, Color color) => BarChartRodData(
    toY: ChartParts.pesos(centavos),
    color: color,
    width: 14,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
  );
}
