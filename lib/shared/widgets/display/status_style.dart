import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../domain/calculators/category_status_calculator.dart';
import 'app_icons.dart';

/// The color and icon for each category status (DESIGN.md section 11).
/// Status chips and progress bars both read from here, so they always agree.
abstract final class StatusStyle {
  static Color colorOf(CategoryStatus status) => switch (status) {
    CategoryStatus.ok || CategoryStatus.onTarget => AppColors.success,
    CategoryStatus.nearLimit ||
    CategoryStatus.behindTarget => AppColors.warning,
    CategoryStatus.over => AppColors.danger,
    // Neutral on purpose: spending exactly the plan, or saving during the
    // period, is not a warning.
    CategoryStatus.atLimit ||
    CategoryStatus.inProgress => AppColors.textSecondary,
  };

  /// Chip background: the matching status container (DESIGN.md section 2.4),
  /// or the Level 2 surface for neutral states.
  static Color containerOf(CategoryStatus status) => switch (status) {
    CategoryStatus.ok || CategoryStatus.onTarget => AppColors.successContainer,
    CategoryStatus.nearLimit ||
    CategoryStatus.behindTarget => AppColors.warningContainer,
    CategoryStatus.over => AppColors.dangerContainer,
    CategoryStatus.atLimit || CategoryStatus.inProgress => AppColors.surface2,
  };

  static IconData iconOf(CategoryStatus status) => switch (status) {
    CategoryStatus.ok || CategoryStatus.onTarget => AppIcons.checkCircle,
    CategoryStatus.nearLimit => AppIcons.warning,
    CategoryStatus.atLimit => AppIcons.gauge,
    CategoryStatus.over => AppIcons.warningOctagon,
    CategoryStatus.inProgress => AppIcons.piggyBank,
    CategoryStatus.behindTarget => AppIcons.trendDown,
  };
}
