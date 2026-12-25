import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/dashboard_aggregator.dart';
import '../../../../domain/calculators/dashboard_range.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/balance_card.dart';
import '../widgets/getting_started_card.dart';
import '../widgets/home_header.dart';
import '../widgets/kpi_grid.dart';
import '../widgets/overview_charts.dart';
import '../widgets/range_chips.dart';
import '../widgets/where_it_went_card.dart';

/// The Home tab: a greeting (PRD 6.13), first steps until they are done
/// (PRD 6.11), this period's balance (PRD 6.12), then totals and charts for
/// a range of periods (PRD 6.8).
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  static const String emptyRangeMessage = 'Nothing in this range.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(dashboardSummaryProvider);
    return AppScaffold(
      body: switch (view) {
        AsyncData(:final value) => _OverviewList(view: value),
        AsyncError() => _HeaderAnd(
          child: EmptyState(
            icon: AppIcons.warningOctagon,
            message:
                "We couldn't load this screen. Your data is still on this "
                'phone.',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(dashboardSummaryProvider),
          ),
        ),
        _ => const _HeaderAnd(
          child: Center(
            child: SizedBox.square(
              dimension: AppIconSize.standard,
              child: CircularProgressIndicator(
                strokeWidth: AppStroke.thin,
                semanticsLabel: 'Loading',
              ),
            ),
          ),
        ),
      },
    );
  }
}

/// The greeting over a loading or error state that fills what is left of the
/// screen. Scrolls when a long greeting leaves too little room.
class _HeaderAnd extends StatelessWidget {
  const _HeaderAnd({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverToBoxAdapter(child: HomeHeader()),
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: AppScaffold.contentBottomPadding(context),
          ),
          child: child,
        ),
      ),
    ],
  );
}

class _OverviewList extends StatelessWidget {
  const _OverviewList({required this.view});

  final DashboardView view;

  @override
  Widget build(BuildContext context) {
    final summary = view.summary;
    return ListView(
      // Room for the Add button, so it never covers the last chart.
      padding: EdgeInsets.only(
        bottom: AppScaffold.contentBottomPadding(context),
      ),
      children: [
        const HomeHeader(),
        // With no data there is always a step left (any expense is data), so
        // the card is what the screen shows instead of an empty state.
        if (!view.gettingStarted.allDone)
          GettingStartedCard(steps: view.gettingStarted),
        if (summary.hasAnyData) ...[
          if (!view.gettingStarted.allDone)
            const SizedBox(height: AppSpacing.sectionGap),
          // Above the range chips, because they do not change it.
          BalanceCard(
            balance: view.balance,
            period: view.currentPeriod,
            formatter: view.formatter,
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          ..._figures(summary),
        ],
      ],
    );
  }

  List<Widget> _figures(DashboardSummary summary) => [
    RangeChips(currentPeriod: view.currentPeriod),
    const SizedBox(height: AppSpacing.sm),
    if (summary.periods.isNotEmpty)
      Text(
        rangeCaption(view),
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    const SizedBox(height: AppSpacing.lg),
    if (summary.periods.isEmpty)
      const EmptyState(
        icon: AppIcons.chartPieSlice,
        message: OverviewScreen.emptyRangeMessage,
      )
    else ...[
      KpiGrid(
        summary: summary,
        formatter: view.formatter,
        // The Balance card already shows this period's income.
        showIncome: view.range is! ThisPeriodRange,
      ),
      if (summary.categoryTotals.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.cardGap),
        WhereItWentCard(
          totals: summary.categoryTotals,
          formatter: view.formatter,
        ),
      ],
      const SizedBox(height: AppSpacing.sectionGap),
      OverviewCharts(summary: summary, formatter: view.formatter),
    ],
  ];
}

/// "Nov 3, 2026 - Dec 2, 2026 · 1 period". Only for a range with periods.
String rangeCaption(DashboardView view) {
  final periods = view.summary.periods;
  final count = periods.length;
  return '${DateFormatter.day(periods.first.start)} - '
      '${DateFormatter.day(periods.last.end)} · '
      '$count ${count == 1 ? 'period' : 'periods'}';
}
