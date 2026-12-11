import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/plan_month_views_provider.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/today_provider.dart';
import '../../../domain/plan/plan_domain.dart';

/// Keys of alerts the user closed. Saved on the device; keyed by month,
/// issue, category id and its numbers.
final dismissedAlertsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(appStateRepositoryProvider).watchDismissedAlerts(),
);

/// Every current alert, most urgent first.
final dashboardAlertsProvider = Provider<AsyncValue<List<PlanAlert>>>(
  (ref) => ref
      .watch(planMonthViewsProvider)
      .whenData((views) => planAlerts(views, ref.watch(todayProvider))),
);

/// The alert to show at the top of the dashboard, or null for none.
final topAlertProvider = Provider<PlanAlert?>((ref) {
  final alerts = ref.watch(dashboardAlertsProvider).value ?? const [];
  // Until dismissals load, show nothing rather than flash a closed alert.
  final dismissed = ref.watch(dismissedAlertsProvider).value;
  if (dismissed == null) return null;
  return topPlanAlert(alerts, dismissed);
});

/// Hides [alert] until its numbers change.
Future<void> dismissDashboardAlert(WidgetRef ref, PlanAlert alert) async {
  final current = ref.read(dashboardAlertsProvider).value ?? const [];
  final dismissed = ref.read(dismissedAlertsProvider).value ?? const {};
  await ref
      .read(appStateRepositoryProvider)
      .setDismissedAlerts(dismissPlanAlert(dismissed, current, alert));
}
