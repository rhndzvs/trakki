import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tonal elevation levels (DESIGN.md section 5). Depth comes from a deeper
/// pink per level, never from shadows or borders.
enum AppSurfaceLevel {
  /// Screen background.
  zero(AppColors.surface0),

  /// Cards and list groups.
  one(AppColors.surface1),

  /// Anything inside a card. Nothing goes deeper than this.
  two(AppColors.surface2);

  const AppSurfaceLevel(this.color);

  final Color color;
}

abstract final class AppElevation {
  static const Color level0 = AppColors.surface0;
  static const Color level1 = AppColors.surface1;
  static const Color level2 = AppColors.surface2;

  /// Bottom sheets and dialogs sit on `surface1` over [overlayScrim].
  static const Color overlay = AppColors.surface1;
  static const Color overlayScrim = AppColors.scrim;

  /// Pressed state: `primary` at 8% over the current surface.
  static const double pressedOverlayOpacity = 0.08;
  static final Color pressedOverlay = AppColors.primary.withValues(
    alpha: pressedOverlayOpacity,
  );
}
