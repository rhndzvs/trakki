import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../../../accounts/presentation/screens/accounts_screen.dart';
import '../../../income/presentation/widgets/payday_card.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/balance_card.dart';
import '../widgets/getting_started_card.dart';
import '../widgets/home_header.dart';
import '../widgets/recent_card.dart';
import '../widgets/where_it_went_card.dart';

/// The Home tab: a greeting (PRD 6.13), first steps until they are done
/// (PRD 6.11), paydays to confirm (PRD 6.18), the balance of all accounts
/// (PRD 6.12), where this period's money went, and its latest transactions
/// (PRD 6.8).
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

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
    final waiting = view.paydays.schedule.waiting();
    return ListView(
      // Room for the Add button, so it never covers the last card.
      padding: EdgeInsets.only(
        bottom: AppScaffold.contentBottomPadding(context),
      ),
      children: [
        const HomeHeader(),
        // With no data there is always a step left (any expense is data), so
        // the card is what the screen shows instead of an empty state.
        if (!view.gettingStarted.allDone)
          GettingStartedCard(steps: view.gettingStarted),
        if (waiting.isNotEmpty) ...[
          if (!view.gettingStarted.allDone)
            const SizedBox(height: AppSpacing.sectionGap),
          PaydayCards(waiting: waiting, view: view.paydays),
        ],
        if (view.summary.hasAnyData || view.hasAccounts) ...[
          if (!view.gettingStarted.allDone || waiting.isNotEmpty)
            const SizedBox(height: AppSpacing.sectionGap),
          BalanceCard(
            balance: view.balance,
            formatter: view.formatter,
            onTap: () => context.push(AccountsScreen.path),
          ),
        ],
        if (view.summary.hasAnyData) ...[
          if (view.currentTotals.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sectionGap),
            WhereItWentCard(
              totals: view.currentTotals,
              formatter: view.formatter,
            ),
          ],
          if (view.recent.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sectionGap),
            RecentCard(
              recent: view.recent,
              formatter: view.formatter,
              sourceNameOf: view.paydays.sourceNameOf,
            ),
          ],
        ],
      ],
    );
  }
}
