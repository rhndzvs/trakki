import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/month_views_provider.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/domain.dart';
import '../../../data/providers/today_provider.dart';

/// Keys of alerts the user closed. Saved on the device.
final dismissedAlertsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(appStateRepositoryProvider).watchDismissedAlerts(),
);

/// Every current alert, most urgent first.
final dashboardAlertsProvider = Provider<AsyncValue<List<DashboardAlert>>>(
  (ref) => ref
      .watch(monthViewsProvider)
      .whenData((views) => dashboardAlerts(views, ref.watch(todayProvider))),
);

/// The alert to show at the top of the dashboard, or null for none.
final topAlertProvider = Provider<DashboardAlert?>((ref) {
  final alerts = ref.watch(dashboardAlertsProvider).value ?? const [];
  // Until dismissals load, show nothing rather than flash a closed alert.
  final dismissed = ref.watch(dismissedAlertsProvider).value;
  if (dismissed == null) return null;
  return topAlert(alerts, dismissed);
});

/// Hides [alert] until its numbers change.
Future<void> dismissDashboardAlert(WidgetRef ref, DashboardAlert alert) async {
  final current = ref.read(dashboardAlertsProvider).value ?? const [];
  final dismissed = ref.read(dismissedAlertsProvider).value ?? const {};
  await ref
      .read(appStateRepositoryProvider)
      .setDismissedAlerts(dismissAlert(dismissed, current, alert));
}
