import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/domain/models/category_style_keys.dart';

void main() {
  test('every color key has a color', () {
    for (final key in CategoryColorKeys.all) {
      expect(CategoryColors.byKey, contains(key), reason: key);
    }
    expect(CategoryColors.byKey, hasLength(CategoryColorKeys.all.length));
  });

  test('unknown keys fall back to pink', () {
    expect(CategoryColors.fromKey('nope'), CategoryColors.pink);
  });
}
