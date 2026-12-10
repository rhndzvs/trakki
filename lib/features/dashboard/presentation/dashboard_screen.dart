import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_icons.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/providers/settings_provider.dart';
import '../../../domain/domain.dart';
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
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        titleSpacing: ContentWidth.titleSpacing(context),
        actions: const [SettingsButton()],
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

class _Content extends ConsumerWidget {
  const _Content({required this.summary, required this.settings});

  final DashboardSummary summary;
  final BudgetSettings? settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = summary;
    final choice = ref.watch(selectedMonthProvider).value;
    final count = s.months.length;

    return ListView(
      padding: ContentWidth.padding(context),
      children: [
        const DashboardAlertBanner(),
        HeroCard(
          label: 'Total Internship Allowance',
          centavos: s.totalAllowance,
          caption: settings == null
              ? null
              : '${Formatters.dateRange(settings!.internshipStart, settings!.internshipEnd)}'
                    ' · $count ${count == 1 ? 'month' : 'months'}',
        ),
        const SizedBox(height: AppSpacing.md),
        KpiRow(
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
        KpiRow(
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
        if (choice != null) ...[
          const SizedBox(height: AppSpacing.xl),
          BudgetSplitCard(
            choice: choice,
            onPick: ref.read(pickedMonthProvider.notifier).pick,
            onOpenMonth: (m) => context.go(AppRoutes.month(m.record.id)),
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
