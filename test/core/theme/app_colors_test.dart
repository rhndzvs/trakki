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

  group('page background', () {
    // Every color used for text. Status colors other than error only color
    // icons and bars, never text.
    const textColors = {
      'text': AppColors.text,
      'mutedOnTint': AppColors.mutedOnTint,
      'primary': AppColors.primary,
      'error': AppColors.error,
    };

    test('white cards stand out from the page by at least 1.08:1', () {
      expect(
        contrast(AppColors.surface, AppColors.background),
        greaterThanOrEqualTo(1.08),
      );
    });

    for (final MapEntry(key: name, value: color) in textColors.entries) {
      test('$name text is at least 4.5:1 on the page and on white', () {
        expect(
          contrast(color, AppColors.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrast(color, AppColors.surface), greaterThanOrEqualTo(4.5));
      });
    }

    test('plain muted text is below AA on the page, so it is not used', () {
      expect(
        contrast(AppColors.mutedText, AppColors.background),
        lessThan(4.5),
      );
      expect(
        contrast(AppColors.mutedText, AppColors.surface),
        greaterThan(4.5),
      );
    });

    test('the theme paints the page with the background color', () {
      final theme = AppTheme.light();
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.appBarTheme.backgroundColor, AppColors.background);
    });

    test('status icons stay at least 3:1 on the page', () {
      for (final c in [AppColors.success, AppColors.warning, AppColors.error]) {
        expect(contrast(c, AppColors.background), greaterThan(3));
      }
    });
  });

  group('calculated fields', () {
    test('their tint differs from the page and from white cards', () {
      // Calculated fields sit both on cards and directly on the page (setup).
      expect(
        contrast(AppColors.calculatedTint, AppColors.background),
        greaterThan(1.1),
      );
      expect(
        contrast(AppColors.calculatedTint, AppColors.surface),
        greaterThan(1.2),
      );
    });

    test('their text keeps AA contrast on the tint', () {
      for (final c in [AppColors.text, AppColors.mutedOnTint]) {
        expect(
          contrast(c, AppColors.calculatedTint),
          greaterThanOrEqualTo(4.5),
        );
      }
      expect(
        contrast(AppColors.mutedText, AppColors.calculatedTint),
        lessThan(4.5),
      );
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
