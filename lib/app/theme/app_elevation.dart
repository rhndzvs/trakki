import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Surface levels (DESIGN.md section 5): white cards with a thin outline on
/// a light grey screen, and a darker grey for anything inside a card. No
/// shadows, except [AppElevation.tabBarShadow].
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

  /// The app's only shadow: a soft one above the bottom tab bar. Cards share
  /// the bar's color, so without it they blend in as they scroll behind it.
  static const double tabBarShadowOpacity = 0.12;
  static const double tabBarShadowBlur = 12;
  static const Offset tabBarShadowOffset = Offset(0, -2);
  static final List<BoxShadow> tabBarShadow = [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: tabBarShadowOpacity),
      blurRadius: tabBarShadowBlur,
      offset: tabBarShadowOffset,
    ),
  ];
}
