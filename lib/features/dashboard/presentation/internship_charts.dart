import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../domain/plan/plan_domain.dart';
import 'allowance_chart.dart';
import 'budget_vs_actual_chart.dart';
import 'chart_card.dart';
import 'chart_descriptions.dart';
import 'chart_legend.dart';
import 'expenses_chart.dart';
import 'savings_chart.dart';

/// The four whole-internship charts, one under the other.
class InternshipCharts extends StatelessWidget {
  const InternshipCharts({super.key, required this.summary});

  final PlanSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    void toMonths() => context.go(AppRoutes.months);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChartCard(
          title: 'Monthly allowance',
          legend: const [LegendItem('Allowance', AppColors.primary)],
          hasData: s.hasIncome,
          emptyMessage:
              'Add a daily rate to your months to see your allowance.',
          emptyActionLabel: 'Go to Months',
          onEmptyAction: toMonths,
          semanticLabel: () => ChartDescriptions.allowance(s),
          chart: () => AllowanceChart(summary: s),
        ),
        const SizedBox(height: AppSpacing.lg),
        ChartCard(
          title: 'Monthly expenses',
          legend: [
            for (final c in ChartDescriptions.spendingCategories(s))
              LegendItem(c.name, c.color),
          ],
          hasData: s.hasSpending,
          emptyMessage:
              'No spending yet. Open a month to add onsite days or entries, '
              'and they will show here.',
          emptyActionLabel: 'Go to Months',
          onEmptyAction: toMonths,
          semanticLabel: () => ChartDescriptions.expenses(s),
          chart: () => ExpensesChart(summary: s),
        ),
        const SizedBox(height: AppSpacing.lg),
        ChartCard(
          title: 'Savings progress',
          legend: [
            LegendItem('Saved', savingsColor(s), isLine: true),
            const LegendItem('Goal', AppColors.mutedText, isLine: true),
          ],
          hasData: s.hasSavingsProgress,
          emptyMessage:
              'No savings goal yet. Add a daily rate to your months to set '
              'one, then record what you save.',
          emptyActionLabel: 'Go to Months',
          onEmptyAction: toMonths,
          semanticLabel: () => ChartDescriptions.savings(s),
          chart: () => SavingsChart(summary: s),
        ),
        const SizedBox(height: AppSpacing.lg),
        ChartCard(
          title: 'Budget vs actual',
          legend: [
            LegendItem(
              'Budget (light)',
              AppColors.mutedText.withValues(
                alpha: BudgetVsActualChart.budgetAlpha,
              ),
            ),
            const LegendItem('Actual (solid)', AppColors.mutedText),
          ],
          hasData: s.categories.any((c) => c.budget > 0 || c.actual > 0),
          emptyMessage:
              'No budgets yet. Add a daily rate to your months to see '
              'budgets next to what you spend.',
          emptyActionLabel: 'Go to Months',
          onEmptyAction: toMonths,
          semanticLabel: () => ChartDescriptions.budgetVsActual(s),
          chart: () => BudgetVsActualChart(summary: s),
        ),
      ],
    );
  }
}
