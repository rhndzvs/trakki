import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../domain/plan/plan_domain.dart';

/// Donut of a month's [split], one slice per category in the plan's order,
/// with the allowance in the middle. Draws only;
/// the amounts and shares come from the domain.
class SplitDonut extends StatelessWidget {
  const SplitDonut({super.key, required this.month, required this.split});

  final PlanMonthView month;
  final PlanSplit split;

  static const size = 232.0;
  static const _ring = 28.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: 3,
              centerSpaceRadius: size / 2 - _ring,
              pieTouchData: PieTouchData(enabled: false),
              sections: [
                for (final s in split.slices)
                  if (s.amount > 0)
                    PieChartSectionData(
                      value: s.amount.toDouble(),
                      color: month.result[s.categoryId]!.category.color,
                      radius: _ring,
                      showTitle: false,
                    ),
              ],
            ),
            duration: AppMotion.of(context),
            curve: AppMotion.curve,
          ),
          // Kept inside the hole at any text size.
          SizedBox(
            width: (size / 2 - _ring) * 1.5,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Allowance',
                  style: AppTextStyles.label,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Formatters.currency(split.income),
                    style: AppTextStyles.kpiValue.copyWith(
                      color: AppColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
