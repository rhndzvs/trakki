import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/core/theme/app_theme.dart';
import 'package:trakki/core/theme/category_palette.dart';

/// WCAG contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('brand', () {
    test('white text on the brand pink is at least 4.5:1', () {
      expect(contrast(Colors.white, AppColors.primary), greaterThan(4.5));
    });

    test('text on the light pink tint keeps AA contrast', () {
      for (final c in [
        AppColors.text,
        AppColors.mutedOnTint,
        AppColors.primary,
      ]) {
        expect(contrast(c, AppColors.primaryTint), greaterThan(4.5));
      }
    });

    test('plain muted text is below AA on the tint, so it is not used', () {
      expect(
        contrast(AppColors.mutedText, AppColors.primaryTint),
        lessThan(4.5),
      );
    });

    test('the red hero figure stays readable on the tint (large text)', () {
      expect(contrast(AppColors.error, AppColors.primaryTint), greaterThan(3));
    });

    test('the theme uses the brand pink and the tint for selected states', () {
      final theme = AppTheme.light();
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.onPrimary, Colors.white);
      expect(theme.colorScheme.secondaryContainer, AppColors.primaryTint);
      expect(theme.navigationBarTheme.indicatorColor, AppColors.primaryTint);
    });
  });

  group('category palette', () {
    test('has eight different colors', () {
      expect(CategoryPalette.values, hasLength(8));
      expect({for (final p in CategoryPalette.values) p.color}, hasLength(8));
    });

    for (final p in CategoryPalette.values) {
      test(
        '${p.name} is at least 3:1 on white, the background and its tint',
        () {
          expect(contrast(p.color, AppColors.surface), greaterThan(3));
          expect(contrast(p.color, AppColors.background), greaterThan(3));
          // Icon badges draw the icon on a 12% tint of its own color.
          final tint = Color.alphaBlend(
            p.color.withValues(alpha: 0.12),
            AppColors.surface,
          );
          expect(contrast(p.color, tint), greaterThan(3));
        },
      );

      test('${p.name} is not a brand or status color, and not pink', () {
        expect(p.color, isNot(AppColors.primary));
        expect(p.color, isNot(AppColors.error));
        expect(p.color, isNot(AppColors.warning));
        final hue = HSLColor.fromColor(p.color).hue;
        expect(hue >= 300 && hue <= 350, isFalse, reason: 'hue $hue');
      });
    }

    test('the default category colors come from the palette', () {
      expect(AppColors.commute, CategoryPalette.sky.color);
      expect(AppColors.savings, CategoryPalette.emerald.color);
      expect(AppColors.wants, CategoryPalette.amber.color);
      expect(AppColors.familySupport, CategoryPalette.violet.color);
    });
  });
}
