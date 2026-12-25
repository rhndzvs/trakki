import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/dashboard_range.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/insights_charts.dart';
import '../widgets/kpi_grid.dart';
import '../widgets/range_chips.dart';
import '../widgets/week_card.dart';

/// The Insights tab: this week's spending by day (PRD 6.15), then totals and
/// charts for a range of periods (PRD 6.8).
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  static const String emptyTitle = 'Nothing to show yet';
  static const String emptyMessage =
      'Log an expense or income to see it here.';
  static const String emptyRangeMessage = 'Nothing in this range.';

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    title: 'Insights',
    body: switch (ref.watch(dashboardSummaryProvider)) {
      AsyncData(:final value) when !value.summary.hasAnyData =>
        const EmptyState(
          icon: AppIcons.chartBar,
          title: emptyTitle,
          message: emptyMessage,
        ),
      AsyncData(:final value) => _InsightsList(view: value),
      AsyncError() => EmptyState(
        icon: AppIcons.warningOctagon,
        message:
            "We couldn't load this screen. Your data is still on this phone.",
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(dashboardSummaryProvider),
      ),
      _ => const Center(
        child: SizedBox.square(
          dimension: AppIconSize.standard,
          child: CircularProgressIndicator(
            strokeWidth: AppStroke.thin,
            semanticsLabel: 'Loading',
          ),
        ),
      ),
    },
  );
}

class _InsightsList extends StatelessWidget {
  const _InsightsList({required this.view});

  final DashboardView view;

  @override
  Widget build(BuildContext context) {
    final summary = view.summary;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        // Above the range chips, because they do not change it.
        WeekCard(week: view.week, formatter: view.formatter),
        const SizedBox(height: AppSpacing.sectionGap),
        RangeChips(currentPeriod: view.currentPeriod),
        const SizedBox(height: AppSpacing.sm),
        if (summary.periods.isNotEmpty)
          Text(rangeCaption(view), style: context.textStyles.bodySmall),
        const SizedBox(height: AppSpacing.lg),
        if (summary.periods.isEmpty)
          const EmptyState(
            icon: AppIcons.chartPieSlice,
            message: InsightsScreen.emptyRangeMessage,
          )
        else ...[
          KpiGrid(
            summary: summary,
            formatter: view.formatter,
            // The Balance card on Home already shows this period's income.
            showIncome: view.range is! ThisPeriodRange,
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          InsightsCharts(summary: summary, formatter: view.formatter),
        ],
      ],
    );
  }
}

/// "Nov 3, 2026 - Dec 2, 2026 · 1 period". Only for a range with periods.
String rangeCaption(DashboardView view) {
  final periods = view.summary.periods;
  final count = periods.length;
  return '${DateFormatter.day(periods.first.start)} - '
      '${DateFormatter.day(periods.last.end)} · '
      '$count ${count == 1 ? 'period' : 'periods'}';
}
