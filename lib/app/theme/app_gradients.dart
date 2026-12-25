import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The app's only gradient: Home's Balance card (DESIGN.md section 5). A
/// test keeps gradients out of every other file.
///
/// White text needs 4.5:1, which fails on the light pink and under the
/// streak. So [base], safe everywhere, fills the card, and the shine over it
/// is lighter than `primary` only inside a circle around the top right
/// corner that ends before the nearest text ([glowSquare], [streakSquare]).
/// Past that circle it fades from `primary` to nothing, which only ever
/// shows a color between the two safe ones.
abstract final class AppGradients {
  /// Deep under most of the text, so the shine stands out against it.
  static const double _deepUntil = 0.25;

  /// The light circle's share of the whole shine; the rest is the fade.
  static const double _lightShare = 0.6;

  /// The streak's strength at its middle.
  static const double _streakOpacity = 0.22;

  static const LinearGradient base = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [AppColors.balanceDeep, AppColors.primary],
    stops: [_deepUntil, 1],
  );

  /// Drawn in [glowSquare].
  static final RadialGradient glow = RadialGradient(
    colors: [
      AppColors.balanceLight,
      Color.lerp(AppColors.balanceLight, AppColors.primary, 0.45)!,
      AppColors.primary,
      AppColors.primary.withValues(alpha: 0),
    ],
    stops: const [0, _lightShare / 2, _lightShare, 1],
  );

  /// Drawn in [streakSquare], then cut to a soft circle by [streakMask].
  static final LinearGradient streak = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [
      AppColors.onPrimary.withValues(alpha: 0),
      AppColors.onPrimary.withValues(alpha: _streakOpacity),
      AppColors.onPrimary.withValues(alpha: 0),
    ],
    stops: const [0.55, 0.7, 0.85],
  );

  // Only its opacity is used. It eases out, because a straight fade leaves
  // a visible edge.
  static final RadialGradient streakMask = RadialGradient(
    colors: [
      for (final opacity in const [1.0, 0.9, 0.65, 0.35, 0.1, 0.0])
        Colors.black.withValues(alpha: opacity),
    ],
  );

  /// Where [glow] goes: around [corner], lighter than `primary` only
  /// within [reach] of it.
  static Rect glowSquare(Offset corner, double reach) =>
      Rect.fromCircle(center: corner, radius: reach / _lightShare);

  /// Where the streak goes: all of it is within [reach] of [corner].
  static Rect streakSquare(Offset corner, double reach) =>
      Rect.fromCircle(center: corner, radius: reach);
}
