import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The seven text styles from DESIGN.md section 3, in the light theme's
/// colors. Widgets use `context.textStyles`, which has the same styles in the
/// current theme's colors, and only the helpers below from here.
abstract final class AppTextStyles {
  static const String fontFamily = 'PlusJakartaSans';

  // Flutter's `height` is a multiplier of font size, so line height / size.
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 18 / 13,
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

  /// Home's greeting is a [headline] that may get this small to stay on one
  /// row, in steps of [greetingStep]. Before the user's text size setting.
  static const double greetingMinSize = 17;
  static const double greetingStep = 0.25;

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

/// The seven styles in one theme's colors. Only the colors differ.
@immutable
class AppTextStyleSet {
  const AppTextStyleSet._({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.bodyStrong,
    required this.bodySmall,
    required this.label,
  });

  static const AppTextStyleSet light = AppTextStyleSet._(
    display: AppTextStyles.display,
    headline: AppTextStyles.headline,
    title: AppTextStyles.title,
    body: AppTextStyles.body,
    bodyStrong: AppTextStyles.bodyStrong,
    bodySmall: AppTextStyles.bodySmall,
    label: AppTextStyles.label,
  );

  static final AppTextStyleSet dark = AppTextStyleSet._(
    display: _primary(AppTextStyles.display),
    headline: _primary(AppTextStyles.headline),
    title: _primary(AppTextStyles.title),
    body: _primary(AppTextStyles.body),
    bodyStrong: _primary(AppTextStyles.bodyStrong),
    bodySmall: _secondary(AppTextStyles.bodySmall),
    label: _secondary(AppTextStyles.label),
  );

  static TextStyle _primary(TextStyle style) =>
      style.copyWith(color: AppDarkColors.textPrimary);
  static TextStyle _secondary(TextStyle style) =>
      style.copyWith(color: AppDarkColors.textSecondary);

  final TextStyle display;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle bodySmall;
  final TextStyle label;
}
