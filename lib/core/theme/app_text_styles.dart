import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Type scale from DESIGN.md. Numeric styles use tabular figures so digits
/// line up in columns.
abstract final class AppTextStyles {
  /// The only font family in the app (DESIGN.md), bundled in
  /// assets/fonts and registered in pubspec.yaml.
  static const fontFamily = 'PlusJakartaSans';

  static const _tabular = [FontFeature.tabularFigures()];

  static const screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  /// The one figure a screen is about, such as the Dashboard's total
  /// allowance (DESIGN.md "Visual direction": large rounded numbers).
  static const heroValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    height: 1.1,
    fontFeatures: _tabular,
  );
  static const kpiValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    fontFeatures: _tabular,
  );
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    color: AppColors.text,
  );
  static const money = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    color: AppColors.text,
    fontFeatures: _tabular,
  );

  /// Also every button and chip label (`labelLarge` in the theme).
  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedText,
    fontFeatures: _tabular,
  );

  /// The smallest text that carries information (DESIGN.md: nothing
  /// informative is below 13).
  static const caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedText,
    fontFeatures: _tabular,
  );

  /// [label] and [caption] for text directly on the page background (not on
  /// a white card or sheet), where plain muted text is under WCAG AA.
  static const labelOnPage = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedOnTint,
    fontFeatures: _tabular,
  );
  static const captionOnPage = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedOnTint,
    fontFeatures: _tabular,
  );
}
