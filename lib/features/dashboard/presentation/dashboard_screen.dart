import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/formatters/formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/large_text.dart';
import '../../../data/providers/settings_provider.dart';
import '../../../domain/domain.dart';
import '../providers/dashboard_summary_provider.dart';
import 'allowance_chart.dart';
import 'budget_vs_actual_chart.dart';
import 'chart_card.dart';
import 'chart_descriptions.dart';
import 'chart_legend.dart';
import 'expenses_chart.dart';
import 'kpi_card.dart';
import 'savings_chart.dart';

/// Whole-internship totals and charts. Everything comes from
/// [dashboardSummaryProvider], so it updates as soon as any month changes.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        titleSpacing: ContentWidth.titleSpacing(context),
      ),
      body: switch (summary) {
        AsyncData(:final value) => _Content(summary: value, settings: settings),
        AsyncError() => const EmptyState(
          icon: Icons.error_rounded,
          message: "Your totals couldn't be loaded. Close the app and open it again.",
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.summary, required this.settings});

  final DashboardSummary summary;
  final BudgetSettings? settings;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    void toMonths() => context.go(AppRoutes.months);

    return ListView(
      padding: ContentWidth.padding(context),
      children: [
        if (settings != null)
          Text(
            '${Formatters.dateRange(settings!.internshipStart, settings!.internshipEnd)}'
            ' · ${s.months.length} ${s.months.length == 1 ? 'month' : 'months'}',
            style: AppTextStyles.label,
          ),
        const SizedBox(height: AppSpacing.md),
        KpiCard(
          label: 'Total Internship Allowance',
          centavos: s.totalAllowance,
          icon: Icons.account_balance_wallet_rounded,
          color: AppColors.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        _KpiRow(
          left: KpiCard(
            label: 'Total Commute Expenses',
            centavos: s.totalCommute,
            icon: BudgetCategory.commute.icon,
            color: AppColors.commute,
          ),
          right: KpiCard(
            label: 'Total Savings',
            centavos: s.totalSavings,
            icon: BudgetCategory.savings.icon,
            color: AppColors.savings,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _KpiRow(
          left: KpiCard(
            label: 'Total Wants Expenses',
            centavos: s.totalWants,
            icon: BudgetCategory.wants.icon,
            color: AppColors.wants,
          ),
          right: KpiCard(
            label: 'Total Family Support',
            centavos: s.totalFamily,
            icon: BudgetCategory.familySupport.icon,
            color: AppColors.familySupport,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ChartCard(
          title: 'Monthly allowance',
          legend: const [LegendItem('Allowance', AppColors.primary)],
          hasData: s.hasAllowance,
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
          legend: const [
            LegendItem('Commute', AppColors.commute),
            LegendItem('Wants', AppColors.wants),
            LegendItem('Family Support', AppColors.familySupport),
          ],
          hasData: s.hasExpenses,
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
          legend: const [
            LegendItem('Saved', AppColors.savings, isLine: true),
            LegendItem('Goal', AppColors.mutedText, isLine: true),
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
          hasData: s.hasBudgets,
          emptyMessage:
              'No budgets yet. Add a daily rate to your months to see '
              'budgets next to what you spend.',
          emptyActionLabel: 'Go to Months',
          onEmptyAction: toMonths,
          semanticLabel: () => ChartDescriptions.budgetVsActual(s),
          chart: () => BudgetVsActualChart(summary: s),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

/// Two KPI cards side by side, matching heights.
/// Two KPI cards side by side with matching heights. With large system text
/// they stack instead, so labels are not broken mid-word in half-width cards.
class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          left,
          const SizedBox(height: AppSpacing.md),
          right,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: right),
        ],
      ),
    );
  }
}
