import 'package:material_ui/material_ui.dart';

import '../../domain/month_health.dart';
import 'status_badge.dart';

/// The status badge for a month, used on month cards and month detail.
class MonthHealthBadge extends StatelessWidget {
  const MonthHealthBadge({super.key, required this.health});

  final MonthHealth health;

  static (BadgeTone, String) styleFor(MonthHealth health) => switch (health) {
    MonthHealth.needsFixing => (BadgeTone.error, 'Over 100%'),
    MonthHealth.needsDailyRate => (BadgeTone.neutral, 'Add daily rate'),
    MonthHealth.overBudget => (BadgeTone.error, 'Over budget'),
    MonthHealth.nearLimit => (BadgeTone.warning, 'Near limit'),
    MonthHealth.onTrack => (BadgeTone.success, 'On track'),
  };

  @override
  Widget build(BuildContext context) {
    final (tone, label) = styleFor(health);
    return StatusBadge(tone: tone, label: label);
  }
}
