import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Light Material 3 theme built from the DESIGN.md tokens.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          // Selected states (navigation indicator, chosen chips) use the
          // light pink tint with dark text.
          secondaryContainer: AppColors.primaryTint,
          onSecondaryContainer: AppColors.text,
          surface: AppColors.surface,
          onSurface: AppColors.text,
          // Material's secondary text (helper text, hints) can sit on the
          // page background, so it uses the darker muted slate.
          onSurfaceVariant: AppColors.mutedOnTint,
          outline: AppColors.outline,
          outlineVariant: AppColors.outline,
          error: AppColors.error,
          onError: Colors.white,
        );

    final inputRadius = BorderRadius.circular(AppSpacing.inputRadius);
    const minTap = Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget);

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.outline,
      textTheme: const TextTheme(
        headlineSmall: AppTextStyles.screenTitle,
        titleMedium: AppTextStyles.sectionTitle,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body,
        labelLarge: AppTextStyles.label,
        bodySmall: AppTextStyles.caption,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.screenTitle,
      ),
      // Cards are flat white: no border, no shadow, no tint. The white card
      // on the slightly darker page is what separates it.
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
      ),
      // Editable fields: white fill, 1px outline, primary border on focus.
      // Calculated fields use their own widget with the tint color.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        // No grey hover fill: it would look like a calculated field.
        hoverColor: Colors.transparent,
        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        // A floating label sits on the field's edge, partly over the page.
        labelStyle: AppTextStyles.labelOnPage,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minTap,
          shape: RoundedRectangleBorder(borderRadius: inputRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minTap,
          shape: RoundedRectangleBorder(borderRadius: inputRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minTap,
          shape: RoundedRectangleBorder(borderRadius: inputRadius),
        ),
      ),
      // The app's white surface, not Material's tinted default, so muted
      // labels in sheets keep their contrast.
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryTint,
      ),
    );
  }
}
