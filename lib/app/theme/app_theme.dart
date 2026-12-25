import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_elevation.dart';
import 'app_spacing.dart';
import 'app_system_bars.dart';
import 'app_text_styles.dart';

/// Builds the app's [ThemeData] from the tokens. The color scheme is set by
/// hand instead of from a seed so every hex matches DESIGN.md exactly.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.primary,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.primaryContainer,
      onSecondaryContainer: AppColors.onPrimaryContainer,
      error: AppColors.danger,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.dangerContainer,
      onErrorContainer: AppColors.textPrimary,
      surface: AppColors.surface0,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerLowest: AppColors.surfaceInput,
      surfaceContainerLow: AppColors.surface1,
      surfaceContainer: AppColors.surface1,
      surfaceContainerHigh: AppColors.surface2,
      surfaceContainerHighest: AppColors.surface2,
      surfaceTint: Colors.transparent,
      shadow: Colors.transparent,
      scrim: AppColors.scrim,
      outline: AppColors.textDisabled,
      outlineVariant: AppColors.outline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: AppElevation.level0,
      textTheme: _textTheme,
      splashColor: AppElevation.pressedOverlay,
      highlightColor: AppElevation.pressedOverlay,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppElevation.level0,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyles.title,
        // An app bar sets its own bar style, so it must match the app's.
        systemOverlayStyle: AppSystemBars.style,
      ),
      cardTheme: const CardThemeData(
        color: AppElevation.level1,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: AppColors.outline, width: AppStroke.hairline),
        ),
      ),
      navigationBarTheme: _navigationBarTheme,
      inputDecorationTheme: _inputDecorationTheme,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        shape: const CircleBorder(),
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        splashColor: AppElevation.pressedOverlay,
      ),
      // Dark text color as the background, light surface as the text, so
      // the message stands out from the light screens with good contrast.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: AppTextStyles.bodySmall.copyWith(
          color: AppColors.surface0,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        circularTrackColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppElevation.overlay,
        modalBackgroundColor: AppElevation.overlay,
        modalBarrierColor: AppElevation.overlayScrim,
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: AppColors.textDisabled,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
      ),
      switchTheme: _switchTheme,
      dialogTheme: const DialogThemeData(
        backgroundColor: AppElevation.overlay,
        barrierColor: AppElevation.overlayScrim,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      // The picker ignores dialogTheme's color and would be `surface2`.
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: AppElevation.overlay,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        dividerColor: AppColors.outline,
      ),
    );
  }

  static const TextTheme _textTheme = TextTheme(
    displaySmall: AppTextStyles.display,
    headlineSmall: AppTextStyles.headline,
    titleLarge: AppTextStyles.title,
    titleMedium: AppTextStyles.bodyStrong,
    bodyLarge: AppTextStyles.body,
    bodyMedium: AppTextStyles.bodySmall,
    labelLarge: AppTextStyles.bodyStrong,
    labelMedium: AppTextStyles.label,
    labelSmall: AppTextStyles.label,
  );

  static final NavigationBarThemeData _navigationBarTheme =
      NavigationBarThemeData(
        height: AppSpacing.tabBarHeight,
        backgroundColor: AppElevation.level1,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        // No pill: the active tab is a filled icon and `primary`.
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppTextStyles.label.copyWith(color: AppColors.primary)
              : AppTextStyles.label,
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
      );

  // On: white thumb on a primary track. Off: secondary thumb on a Level 2
  // track, whose dark thumb is easy to see without a track outline.
  static final SwitchThemeData _switchTheme = SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return AppColors.surface1;
      }
      return states.contains(WidgetState.selected)
          ? AppColors.onPrimary
          : AppColors.textSecondary;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return AppColors.surface2;
      }
      return states.contains(WidgetState.selected)
          ? AppColors.primary
          : AppColors.surface2;
    }),
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    overlayColor: WidgetStatePropertyAll(AppElevation.pressedOverlay),
  );

  // Inputs are white and so are cards and sheets, so an input needs a line
  // darker than `outline` to be found.
  static const OutlineInputBorder _restingBorder = OutlineInputBorder(
    borderRadius: AppRadius.smAll,
    borderSide: BorderSide(
      color: AppColors.textDisabled,
      width: AppStroke.hairline,
    ),
  );
  static const double _focusBorderWidth = AppStroke.thin;

  static final InputDecorationThemeData _inputDecorationTheme =
      InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surfaceInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        labelStyle: AppTextStyles.label,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        // Hints must be read, so not `textDisabled`.
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        helperStyle: AppTextStyles.bodySmall,
        errorStyle: AppTextStyles.bodySmall,
        border: _restingBorder,
        enabledBorder: _restingBorder,
        disabledBorder: _restingBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(
            color: AppColors.primary,
            width: _focusBorderWidth,
          ),
        ),
        errorBorder: _restingBorder,
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(
            color: AppColors.danger,
            width: _focusBorderWidth,
          ),
        ),
      );
}
