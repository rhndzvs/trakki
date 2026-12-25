import 'package:material_ui/material_ui.dart';

import '../../domain/models/category_style_keys.dart';
import 'app_colors.dart';
import 'app_elevation.dart';
import 'app_text_styles.dart';

/// Every color of one theme (DESIGN.md section 2). It is part of the
/// [ThemeData], so a widget that reads `context.colors` is drawn again when
/// the phone switches between light and dark.
///
/// Widgets never use [AppColors] or [AppDarkColors] directly: those are fixed
/// and would stay the same in both themes. A test checks it.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette._({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.primarySoft,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.surface0,
    required this.surface1,
    required this.surface2,
    required this.surfaceInput,
    required this.outline,
    required this.scrim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.textHint,
    required this.success,
    required this.warning,
    required this.danger,
    required this.successContainer,
    required this.warningContainer,
    required this.dangerContainer,
    required this._categories,
    this.mascotShadow,
  });

  static const AppPalette light = AppPalette._(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    accent: AppColors.primary,
    primarySoft: AppColors.primarySoft,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    surface0: AppColors.surface0,
    surface1: AppColors.surface1,
    surface2: AppColors.surface2,
    surfaceInput: AppColors.surfaceInput,
    outline: AppColors.outline,
    scrim: AppColors.scrim,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textDisabled: AppColors.textDisabled,
    textHint: AppColors.textHint,
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    successContainer: AppColors.successContainer,
    warningContainer: AppColors.warningContainer,
    dangerContainer: AppColors.dangerContainer,
    categories: CategoryColors.byKey,
  );

  static const AppPalette dark = AppPalette._(
    brightness: Brightness.dark,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    accent: AppDarkColors.accent,
    primarySoft: AppDarkColors.primarySoft,
    primaryContainer: AppDarkColors.primaryContainer,
    onPrimaryContainer: AppDarkColors.onPrimaryContainer,
    surface0: AppDarkColors.surface0,
    surface1: AppDarkColors.surface1,
    surface2: AppDarkColors.surface2,
    surfaceInput: AppDarkColors.surfaceInput,
    outline: AppDarkColors.outline,
    scrim: AppDarkColors.scrim,
    textPrimary: AppDarkColors.textPrimary,
    textSecondary: AppDarkColors.textSecondary,
    textDisabled: AppDarkColors.textDisabled,
    textHint: AppDarkColors.textHint,
    success: AppDarkColors.success,
    warning: AppDarkColors.warning,
    danger: AppDarkColors.danger,
    successContainer: AppDarkColors.successContainer,
    warningContainer: AppDarkColors.warningContainer,
    dangerContainer: AppDarkColors.dangerContainer,
    categories: AppDarkColors.categoryByKey,
    mascotShadow: AppDarkColors.surface2,
  );

  final Brightness brightness;

  /// Fills with [onPrimary] on top: buttons, chips, the Add button.
  final Color primary;
  final Color onPrimary;

  /// Pink that sits directly on a surface: text, icons, focus, progress, and
  /// charts. In light it is [primary], which is too dark for that in dark.
  final Color accent;

  /// Quiet pink beside [accent]: inactive page dots, budget bars, targets.
  final Color primarySoft;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  final Color surface0;
  final Color surface1;
  final Color surface2;
  final Color surfaceInput;
  final Color outline;
  final Color scrim;

  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  /// Placeholders in empty fields, only on [surfaceInput].
  final Color textHint;

  final Color success;
  final Color warning;
  final Color danger;
  final Color successContainer;
  final Color warningContainer;
  final Color dangerContainer;

  /// Recolors the mascot's ground shadow. Null keeps the picture's own light
  /// grey, which would glow on a dark screen.
  final Color? mascotShadow;

  final Map<String, Color> _categories;

  /// A category's color from its saved key. Falls back to pink, so a stale
  /// or unknown key never crashes a screen.
  Color category(String key) =>
      _categories[key] ?? _categories[CategoryColorKeys.pink]!;

  Color surfaceOf(AppSurfaceLevel level) => switch (level) {
    AppSurfaceLevel.zero => surface0,
    AppSurfaceLevel.one => surface1,
    AppSurfaceLevel.two => surface2,
  };

  /// Pressed state on any surface.
  Color get pressedOverlay =>
      accent.withValues(alpha: AppElevation.pressedOverlayOpacity);

  /// The same on a [primary] fill, where [pressedOverlay] cannot be seen.
  Color get pressedOverlayOnPrimary =>
      onPrimary.withValues(alpha: AppElevation.pressedOverlayOpacity);

  /// The faint line between two figures on a [primary] fill. Decoration.
  Color get dividerOnPrimary =>
      onPrimary.withValues(alpha: AppElevation.dividerOnPrimaryOpacity);

  /// The type scale in this theme's text colors.
  AppTextStyleSet get textStyles => switch (brightness) {
    Brightness.light => AppTextStyleSet.light,
    Brightness.dark => AppTextStyleSet.dark,
  };

  /// There are only two palettes, so nothing is ever changed one by one.
  @override
  AppPalette copyWith() => this;

  /// Themes switch at once (`TrakkiApp`), so there is nothing in between.
  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// How widgets read the theme.
extension AppThemeContext on BuildContext {
  /// The light palette when there is no app theme above, as in a small test.
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  AppTextStyleSet get textStyles => colors.textStyles;
}
