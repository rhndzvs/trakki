import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/messages/alert_messages.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/warning_banner.dart';
import '../../../domain/domain.dart';
import '../providers/dashboard_alert_provider.dart';

/// The most urgent budget issue, at the top of the Dashboard. Closing it
/// hides that issue until its numbers change; the next one, if any, takes
/// its place.
class DashboardAlertBanner extends ConsumerWidget {
  const DashboardAlertBanner({super.key});

  static BannerTone _tone(IssueType type) => switch (type) {
    IssueType.nearLimit => BannerTone.warning,
    IssueType.overAllocated ||
    IssueType.overBudget ||
    IssueType.commuteOverBudget => BannerTone.error,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alert = ref.watch(topAlertProvider);
    final duration = AppMotion.of(context);

    return AnimatedSize(
      duration: duration,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        child: alert == null
            ? const SizedBox(width: double.infinity)
            : Padding(
                key: ValueKey(alert.key),
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: WarningBanner(
                  tone: _tone(alert.issue.type),
                  message: AlertMessages.headline(alert),
                  detail: AlertMessages.nextStep(alert),
                  actionLabel: AlertMessages.openMonth(alert),
                  onAction: () =>
                      context.go(AppRoutes.month(alert.month.record.id)),
                  onDismiss: () => _dismiss(context, ref, alert),
                ),
              ),
      ),
    );
  }

  Future<void> _dismiss(
    BuildContext context,
    WidgetRef ref,
    DashboardAlert alert,
  ) async {
    try {
      await dismissDashboardAlert(ref, alert);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't close the alert. Try again.")),
        );
      }
    }
  }
}
