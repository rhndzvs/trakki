import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../../../shell/presentation/app_tab.dart';
import '../../../shell/presentation/providers/period_providers.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/notification_tile.dart';

/// What needs attention in today's period (PRD 6.14). Opened by the bell on
/// Home. The list follows the data, so nothing is stored or marked as read.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static const String path = '/overview/notifications';
  static const String emptyMessage = 'Nothing needs your attention.';

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    title: 'Notifications',
    leading: AppIconButton(
      icon: AppIcons.arrowLeft,
      semanticLabel: 'Back',
      onPressed: () => context.pop(),
    ),
    body: switch (ref.watch(dashboardSummaryProvider)) {
      AsyncData(:final value) when value.alerts.isEmpty => const EmptyState(
        icon: AppIcons.bell,
        message: emptyMessage,
      ),
      AsyncData(:final value) => _NotificationList(view: value),
      AsyncError() => EmptyState(
        icon: AppIcons.warningOctagon,
        message:
            "We couldn't load your notifications. Your data is still on this "
            'phone.',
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

class _NotificationList extends ConsumerWidget {
  const _NotificationList({required this.view});

  final DashboardView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openBudget() {
      // Budget may have been left on an older period.
      ref.read(selectedPeriodProvider.notifier).backToCurrent();
      // On top of this screen, so Back returns here.
      context.push(AppTab.budget.path);
    }

    final alerts = view.alerts;
    final tiles = [
      if (alerts.overIncomeBy case final overBy?)
        NotificationTile.overIncome(
          overBy: overBy,
          formatter: view.formatter,
          onTap: openBudget,
        ),
      for (final line in alerts.lines)
        NotificationTile.category(
          line: line,
          formatter: view.formatter,
          onTap: openBudget,
        ),
    ];
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      itemCount: tiles.length,
      itemBuilder: (context, index) => tiles[index],
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.cardGap),
    );
  }
}
