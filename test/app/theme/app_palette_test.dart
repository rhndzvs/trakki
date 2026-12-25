import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/domain/models/category_style_keys.dart';

import '../../support/contrast.dart';

/// What WCAG asks of icons, chart shapes, and large text.
const double _minShapeContrast = 3;

/// The dark colors of DESIGN.md section 2, and how widgets get their colors.
void main() {
  const dark = AppPalette.dark;
  final surfaces = {
    'surface0': dark.surface0,
    'surface1': dark.surface1,
    'surface2': dark.surface2,
  };

  void expectContrast(String name, Color front, Color back, double least) =>
      expect(contrast(front, back), greaterThanOrEqualTo(least), reason: name);

  test('the light palette is exactly the light tokens', () {
    const light = AppPalette.light;
    expect(light.surface0, const Color(0xFFF7F7F8));
    expect(light.surface1, const Color(0xFFFFFFFF));
    expect(light.surface2, const Color(0xFFEDEDF0));
    expect(light.outline, const Color(0xFFECECEF));
    expect(light.primary, const Color(0xFFC93B73));
    expect(light.accent, light.primary);
    expect(light.primarySoft, const Color(0xFFF8B4CB));
    expect(light.mascotShadow, isNull);
    expect(light.textStyles.body, AppTextStyles.body);
  });

  test('the dark palette is DESIGN.md section 2', () {
    expect(dark.surface0, const Color(0xFF111113));
    expect(dark.surface1, const Color(0xFF1B1B1E));
    expect(dark.surface2, const Color(0xFF2A2A2F));
    expect(dark.surfaceInput, const Color(0xFF1B1B1E));
    expect(dark.outline, const Color(0xFF2C2C31));
    expect(dark.scrim.withValues(alpha: 1), const Color(0xFF000000));
    expect(dark.scrim.a, moreOrLessEquals(0.6, epsilon: 0.001));
    expect(dark.textPrimary, const Color(0xFFF2F2F4));
    expect(dark.textSecondary, const Color(0xFFA6A6AE));
    expect(dark.textDisabled, const Color(0xFF6A6A72));
    expect(dark.primary, const Color(0xFFC93B73));
    expect(dark.onPrimary, const Color(0xFFFFFFFF));
    expect(dark.accent, const Color(0xFFF07FA8));
    expect(dark.primarySoft, const Color(0xFF8A4A63));
    expect(dark.primaryContainer, const Color(0xFF3D1B2A));
    expect(dark.onPrimaryContainer, const Color(0xFFF8B4CB));
    expect(dark.success, const Color(0xFF5CC493));
    expect(dark.warning, const Color(0xFFE5A84B));
    expect(dark.danger, const Color(0xFFF2705C));
    expect(dark.successContainer, const Color(0xFF15321F));
    expect(dark.warningContainer, const Color(0xFF35280F));
    expect(dark.dangerContainer, const Color(0xFF3A1C18));
    expect(dark.category(CategoryColorKeys.plum), const Color(0xFFA8609A));
  });

  test('dark: text is readable on every surface', () {
    final texts = {
      'textPrimary': dark.textPrimary,
      'textSecondary': dark.textSecondary,
      'accent': dark.accent,
      'success': dark.success,
      'warning': dark.warning,
      'danger': dark.danger,
    };
    for (final MapEntry(key: surface, value: back) in surfaces.entries) {
      for (final MapEntry(key: text, value: front) in texts.entries) {
        expectContrast('$text on $surface', front, back, minTextContrast);
      }
    }
  });

  test('dark: text on filled colors is readable', () {
    for (final (name, front, back) in [
      ('button', dark.onPrimary, dark.primary),
      ('selected', dark.onPrimaryContainer, dark.primaryContainer),
      ('selected tile title', dark.textPrimary, dark.primaryContainer),
      ('selected tile text', dark.textSecondary, dark.primaryContainer),
      ('selected check', dark.accent, dark.primaryContainer),
      ('success banner', dark.textPrimary, dark.successContainer),
      ('warning banner', dark.textPrimary, dark.warningContainer),
      ('danger banner', dark.textPrimary, dark.dangerContainer),
      ('success icon', dark.success, dark.successContainer),
      ('warning icon', dark.warning, dark.warningContainer),
      ('danger icon', dark.danger, dark.dangerContainer),
      ('snackbar', dark.surface0, dark.textPrimary),
      ('input', dark.textPrimary, dark.surfaceInput),
      ('hint', dark.textHint, dark.surfaceInput),
    ]) {
      expectContrast(name, front, back, minTextContrast);
    }
  });

  test('a placeholder is readable and clearly not typed text', () {
    for (final (name, colors) in [
      ('light', AppPalette.light),
      ('dark', AppPalette.dark),
    ]) {
      expectContrast(
        '$name, on the field',
        colors.textHint,
        colors.surfaceInput,
        minTextContrast,
      );
      expectContrast(
        '$name, beside typed text',
        colors.textHint,
        colors.textPrimary,
        _minShapeContrast,
      );
    }
  });

  test('dark: shapes can be seen', () {
    for (final key in CategoryColorKeys.all) {
      for (final MapEntry(key: surface, value: back) in surfaces.entries) {
        expectContrast(
          '$key on $surface',
          dark.category(key),
          back,
          _minShapeContrast,
        );
      }
    }
    expectContrast(
      'line around an input',
      dark.textDisabled,
      dark.surfaceInput,
      _minShapeContrast,
    );
    // The word "Trakki" on the splash: a picture, and large text.
    expectContrast(
      'splash word',
      dark.primary,
      dark.surface0,
      _minShapeContrast,
    );
  });

  test('each theme carries its own palette, text, and brightness', () {
    for (final (theme, palette) in [
      (AppTheme.light, AppPalette.light),
      (AppTheme.dark, AppPalette.dark),
    ]) {
      expect(theme.extension<AppPalette>(), palette);
      expect(theme.brightness, palette.brightness);
      expect(theme.scaffoldBackgroundColor, palette.surface0);
      expect(theme.bottomSheetTheme.backgroundColor, palette.surface1);
      expect(theme.dialogTheme.backgroundColor, palette.surface1);
      expect(theme.datePickerTheme.backgroundColor, palette.surface1);
      expect(theme.navigationBarTheme.backgroundColor, palette.surface1);
      expect(theme.snackBarTheme.backgroundColor, palette.textPrimary);
      expect(theme.textTheme.bodyLarge!.color, palette.textPrimary);
      final inputs = theme.inputDecorationTheme;
      expect(inputs.fillColor, palette.surfaceInput);
      expect(inputs.enabledBorder!.borderSide.color, palette.textDisabled);
      expect(
        inputs.focusedBorder!.borderSide,
        BorderSide(color: palette.accent, width: AppStroke.thin),
      );
    }
  });

  test('the two type scales differ only in color', () {
    final light = AppPalette.light.textStyles;
    final night = AppPalette.dark.textStyles;
    for (final (day, dusk) in [
      (light.display, night.display),
      (light.headline, night.headline),
      (light.title, night.title),
      (light.body, night.body),
      (light.bodyStrong, night.bodyStrong),
      (light.bodySmall, night.bodySmall),
      (light.label, night.label),
    ]) {
      expect(dusk.copyWith(color: day.color), day);
      final isMain = day.color == AppColors.textPrimary;
      expect(dusk.color, isMain ? dark.textPrimary : dark.textSecondary);
    }
  });

  test('widgets get colors and text styles only from the theme', () {
    // Fixed values would stay light in the dark theme. Confetti keeps its
    // bright colors on purpose.
    final fixed = RegExp(
      r'\b(AppColors|AppDarkColors|CategoryColors)\.'
      r'|\bAppPalette\.(light|dark)\b'
      r'|\bAppTextStyles\.'
      r'(display|headline|title|body|bodyStrong|bodySmall|label)\b'
      r'|\bColor\(0x'
      r'|\bColors\.(?!transparent\b)',
    );
    final offenders = [
      for (final folder in ['lib/shared', 'lib/features'])
        for (final file in Directory(
          folder,
        ).listSync(recursive: true).whereType<File>())
          if (file.path.endsWith('.dart') &&
              file.readAsStringSync().contains(fixed))
            file.path,
    ];
    expect(offenders, isEmpty);
  });
}
