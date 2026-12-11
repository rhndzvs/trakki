import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import 'status_badge.dart';

/// The status badge for a month, used on month cards and month detail.
class MonthHealthBadge extends StatelessWidget {
  const MonthHealthBadge({super.key, required this.health});

  final PlanMonthHealth health;

  static (BadgeTone, String) styleFor(PlanMonthHealth health) =>
      switch (health) {
        PlanMonthHealth.needsFixing => (BadgeTone.error, 'Over 100%'),
        PlanMonthHealth.needsIncome => (BadgeTone.neutral, 'Add daily rate'),
        PlanMonthHealth.overBudget => (BadgeTone.error, 'Over budget'),
        PlanMonthHealth.nearLimit => (BadgeTone.warning, 'Near limit'),
        PlanMonthHealth.onTrack => (BadgeTone.success, 'On track'),
      };

  @override
  Widget build(BuildContext context) {
    final (tone, label) = styleFor(health);
    return StatusBadge(tone: tone, label: label);
  }
}
