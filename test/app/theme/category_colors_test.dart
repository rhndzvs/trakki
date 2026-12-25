import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/domain/models/category_style_keys.dart';

void main() {
  test('every color key has a color in both themes', () {
    for (final colors in [CategoryColors.byKey, AppDarkColors.categoryByKey]) {
      expect(colors.keys, unorderedEquals(CategoryColorKeys.all));
    }
  });

  test('unknown keys fall back to pink', () {
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      expect(palette.category('nope'), CategoryColors.pink);
    }
  });

  test('only plum is different in dark', () {
    for (final key in CategoryColorKeys.all) {
      expect(AppPalette.light.category(key), CategoryColors.byKey[key]);
      expect(
        AppPalette.dark.category(key),
        key == CategoryColorKeys.plum
            ? AppDarkColors.plum
            : CategoryColors.byKey[key],
        reason: key,
      );
    }
  });
}
