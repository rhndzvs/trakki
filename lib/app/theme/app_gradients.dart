import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The app's only gradient: Home's Balance card (DESIGN.md section 5). A
/// test keeps gradients out of every other file.
///
/// White text needs 4.5:1, which fails on the light pink and under the
/// streak. So [base], safe everywhere, fills the card, and [light] and
/// [streak] show only in a corner with no content, faded out by [fadeLeft]
/// and [fadeDown] before they reach any.
abstract final class AppGradients {
  /// Where the gradient reaches `primary`.
  static const double _primaryStop = 0.55;

  /// The streak's strength at its middle.
  static const double _streakOpacity = 0.22;

  /// The light corner is one part wide; the text beside it gets the rest.
  static const int cornerFlex = 1;
  static const int textFlex = 2;

  static const LinearGradient base = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [AppColors.balanceDeep, AppColors.primary],
    stops: [0, _primaryStop],
  );

  static const LinearGradient light = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [AppColors.primary, AppColors.balanceLight],
  );

  static final LinearGradient streak = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [
      AppColors.onPrimary.withValues(alpha: 0),
      AppColors.onPrimary.withValues(alpha: _streakOpacity),
      AppColors.onPrimary.withValues(alpha: 0),
    ],
    stops: const [0.5, 0.72, 0.94],
  );

  // Masks: only their opacity is used. They ease in and out, because a
  // straight fade leaves a visible edge.
  static final List<Color> _ease = [
    for (final opacity in const [0.0, 0.1, 0.35, 0.65, 0.9, 1.0])
      Colors.black.withValues(alpha: opacity),
  ];
  static final LinearGradient fadeLeft = LinearGradient(colors: _ease);
  static final LinearGradient fadeDown = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: _ease,
  );
}
