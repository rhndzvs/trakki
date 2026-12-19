import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The seven text styles from DESIGN.md section 3. Use only these.
abstract final class AppTextStyles {
  static const String fontFamily = 'PlusJakartaSans';

  // Flutter's `height` is a multiplier of font size, so line height / size.
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  /// How a one-line label inside a button or pill places its text, so the
  /// letters look centered in the box.
  ///
  /// Why: Plus Jakarta Sans has a tall ascender (1038 of 1000 units, while
  /// capitals reach only 745) and a short descender (222). The empty space
  /// above capitals is larger than the space below the baseline, so text
  /// centered by its line box looks too low. Splitting the extra line height
  /// evenly, and not adding it above the first line, moves the text up by
  /// about the size of that difference at every font size and text scale.
  /// Use it on the label's `Text`; never nudge a label with padding.
  static const TextHeightBehavior labelHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Adds tabular figures so digits line up in lists of amounts.
  static TextStyle money(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
