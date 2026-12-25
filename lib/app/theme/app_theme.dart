import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_spacing.dart';
import 'app_system_bars.dart';
import 'app_text_styles.dart';

/// Builds the app's [ThemeData] from the tokens. The color scheme is set by
/// hand instead of from a seed so every hex matches DESIGN.md exactly.
abstract final class AppTheme {
  static final ThemeData light = _build(AppPalette.light);
  static final ThemeData dark = _build(AppPalette.dark);

  static ThemeData _build(AppPalette colors) {
    final text = colors.textStyles;
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme(colors),
      extensions: [colors],
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: colors.surface0,
      textTheme: _textTheme(text),
      splashColor: colors.pressedOverlay,
      highlightColor: colors.pressedOverlay,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface0,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.title,
        // An app bar sets its own bar style, so it must match the app's.
        systemOverlayStyle: AppSystemBars.styleFor(colors.brightness),
      ),
      cardTheme: CardThemeData(
        color: colors.surface1,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: colors.outline, width: AppStroke.hairline),
        ),
      ),
      navigationBarTheme: _navigationBarTheme(colors),
      inputDecorationTheme: _inputDecorationTheme(colors),
      // Without these, the cursor and the selection would be `primary`,
      // which is too dark on a dark input.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent,
        selectionColor: colors.accent.withValues(alpha: _selectionOpacity),
        selectionHandleColor: colors.accent,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: const CircleBorder(),
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        splashColor: colors.pressedOverlay,
      ),
      // The text color as the background and the screen color as the text, so
      // the message stands out from the screen in both themes: dark on light,
      // light on dark.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.textPrimary,
        contentTextStyle: text.bodySmall.copyWith(color: colors.surface0),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent,
        circularTrackColor: Colors.transparent,
      ),
      // Bottom sheets and dialogs sit on `surface1` over the scrim.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface1,
        modalBackgroundColor: colors.surface1,
        modalBarrierColor: colors.scrim,
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: colors.textDisabled,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
      ),
      switchTheme: _switchTheme(colors),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface1,
        barrierColor: colors.scrim,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      datePickerTheme: _datePickerTheme(colors),
    );
  }

  // Flutter's own strengths for selected text and for disabled days.
  static const double _selectionOpacity = 0.4;
  static const double _disabledDayOpacity = 0.38;

  static ColorScheme _colorScheme(AppPalette colors) => ColorScheme(
    brightness: colors.brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.primaryContainer,
    onPrimaryContainer: colors.onPrimaryContainer,
    secondary: colors.primary,
    onSecondary: colors.onPrimary,
    secondaryContainer: colors.primaryContainer,
    onSecondaryContainer: colors.onPrimaryContainer,
    error: colors.danger,
    // The dark theme's danger is light, so it needs dark text on it.
    onError: switch (colors.brightness) {
      Brightness.light => colors.onPrimary,
      Brightness.dark => colors.surface0,
    },
    errorContainer: colors.dangerContainer,
    onErrorContainer: colors.textPrimary,
    surface: colors.surface0,
    onSurface: colors.textPrimary,
    onSurfaceVariant: colors.textSecondary,
    surfaceContainerLowest: colors.surfaceInput,
    surfaceContainerLow: colors.surface1,
    surfaceContainer: colors.surface1,
    surfaceContainerHigh: colors.surface2,
    surfaceContainerHighest: colors.surface2,
    surfaceTint: Colors.transparent,
    shadow: Colors.transparent,
    scrim: colors.scrim,
    outline: colors.textDisabled,
    outlineVariant: colors.outline,
  );

  static TextTheme _textTheme(AppTextStyleSet text) => TextTheme(
    displaySmall: text.display,
    headlineSmall: text.headline,
    titleLarge: text.title,
    titleMedium: text.bodyStrong,
    bodyLarge: text.body,
    bodyMedium: text.bodySmall,
    labelLarge: text.bodyStrong,
    labelMedium: text.label,
    labelSmall: text.label,
  );

  // The picker ignores dialogTheme's color and would be `surface2`. Its pink
  // text (today, Cancel, OK) would be `primary`, too dark on a dark dialog.
  static DatePickerThemeData _datePickerTheme(AppPalette colors) {
    final button = TextButton.styleFrom(foregroundColor: colors.accent);
    return DatePickerThemeData(
      backgroundColor: colors.surface1,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      dividerColor: colors.outline,
      todayBorder: BorderSide(color: colors.accent),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.onPrimary;
        }
        return states.contains(WidgetState.disabled)
            ? colors.textPrimary.withValues(alpha: _disabledDayOpacity)
            : colors.accent;
      }),
      cancelButtonStyle: button,
      confirmButtonStyle: button,
    );
  }

  static NavigationBarThemeData _navigationBarTheme(AppPalette colors) {
    final label = colors.textStyles.label;
    return NavigationBarThemeData(
      height: AppSpacing.tabBarHeight,
      backgroundColor: colors.surface1,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      // No pill: the active tab is a filled icon and `accent`.
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? label.copyWith(color: colors.accent)
            : label,
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.accent
              : colors.textSecondary,
        ),
      ),
    );
  }

  // On: white thumb on a primary track. Off: secondary thumb on a Level 2
  // track, whose thumb is easy to see without a track outline.
  static SwitchThemeData _switchTheme(AppPalette colors) => SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return colors.surface1;
      }
      return states.contains(WidgetState.selected)
          ? colors.onPrimary
          : colors.textSecondary;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return colors.surface2;
      }
      return states.contains(WidgetState.selected)
          ? colors.primary
          : colors.surface2;
    }),
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    overlayColor: WidgetStatePropertyAll(colors.pressedOverlay),
  );

  static InputDecorationThemeData _inputDecorationTheme(AppPalette colors) {
    final text = colors.textStyles;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: AppRadius.smAll,
      borderSide: BorderSide(color: color, width: width),
    );
    // Inputs have the same color as cards and sheets, so an input needs a
    // line stronger than `outline` to be found.
    final resting = border(colors.textDisabled, AppStroke.hairline);

    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceInput,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      labelStyle: text.label,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      // Hints must be read, so not `textDisabled`.
      hintStyle: text.body.copyWith(color: colors.textSecondary),
      helperStyle: text.bodySmall,
      errorStyle: text.bodySmall,
      border: resting,
      enabledBorder: resting,
      disabledBorder: resting,
      focusedBorder: border(colors.accent, AppStroke.thin),
      errorBorder: resting,
      focusedErrorBorder: border(colors.danger, AppStroke.thin),
    );
  }
}
