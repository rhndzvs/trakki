import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/theme/category_icons.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/providers/plan_providers.dart';
import '../../../domain/plan/plan_domain.dart';
import '../providers/dashboard_summary_provider.dart';
import '../providers/selected_month_provider.dart';
import 'budget_split_card.dart';
import 'dashboard_alert_banner.dart';
import 'hero_card.dart';
import 'internship_charts.dart';
import 'kpi_card.dart';
import 'kpi_row.dart';

/// The internship at a glance, most important first: an alert if something
/// needs attention, the total allowance, one month's budget split, then the
/// whole-internship charts. Everything updates as soon as any month changes.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final plan = ref.watch(planProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        titleSpacing: ContentWidth.titleSpacing(context),
        actions: const [SettingsButton()],
      ),
      body: switch (summary) {
        AsyncData(value: final PlanSummary value) when plan != null => _Content(
          summary: value,
          plan: plan,
        ),
        AsyncError() => const EmptyState(
          icon: Icons.error_rounded,
          message: "Your totals couldn't be loaded. Close the app and open it again.",
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.summary, required this.plan});

  final PlanSummary summary;
  final Plan plan;

  /// "Total Savings", "Total Wants Expenses": one card per category.
  static String _kpiLabel(Category c) => c.kind == CategoryKind.savings
      ? 'Total ${c.name}'
      : 'Total ${c.name} Expenses';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = summary;
    final choice = ref.watch(selectedMonthProvider).value;
    final count = s.months.length;
    final end = plan.endDate;
    final kpis = [
      for (final c in s.categories)
        KpiCard(
          label: _kpiLabel(c.category),
          centavos: c.actual,
          icon: c.category.icon,
          color: c.category.color,
        ),
    ];

    return ListView(
      padding: ContentWidth.padding(context),
      children: [
        const DashboardAlertBanner(),
        HeroCard(
          label: 'Total Internship Allowance',
          centavos: s.totalIncome,
          caption: end == null || !s.range.isWholePlan
              ? 'Last ${s.months.length} months'
              : '${Formatters.dateRange(plan.startDate, end)}'
                    ' · $count ${count == 1 ? 'month' : 'months'}',
        ),
        // Two KPI cards per row, in the plan's category order.
        for (var i = 0; i < kpis.length; i += 2) ...[
          const SizedBox(height: AppSpacing.md),
          if (i + 1 < kpis.length)
            KpiRow(left: kpis[i], right: kpis[i + 1])
          else
            kpis[i],
        ],
        if (choice != null) ...[
          const SizedBox(height: AppSpacing.xl),
          BudgetSplitCard(
            choice: choice,
            onPick: ref.read(pickedMonthProvider.notifier).pick,
            onOpenMonth: (m) => context.go(AppRoutes.month(m.month.id)),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        Semantics(
          header: true,
          child: const Text(
            'Whole internship',
            style: AppTextStyles.sectionTitle,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        InternshipCharts(summary: s),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
