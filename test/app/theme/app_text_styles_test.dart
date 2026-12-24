import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_text_styles.dart';

/// The type scale in DESIGN.md section 3.
void main() {
  for (final (name, style, size, lineHeight, weight) in [
    ('display', AppTextStyles.display, 28, 36, FontWeight.w800),
    ('headline', AppTextStyles.headline, 20, 28, FontWeight.w700),
    ('title', AppTextStyles.title, 16, 22, FontWeight.w700),
    ('body', AppTextStyles.body, 14, 20, FontWeight.w400),
    ('bodyStrong', AppTextStyles.bodyStrong, 14, 20, FontWeight.w600),
    ('bodySmall', AppTextStyles.bodySmall, 13, 18, FontWeight.w400),
    ('label', AppTextStyles.label, 12, 16, FontWeight.w600),
  ]) {
    test('$name is $size / $lineHeight', () {
      expect(style.fontSize, size);
      expect(
        style.fontSize! * style.height!,
        moreOrLessEquals(lineHeight.toDouble()),
      );
      expect(style.fontWeight, weight);
    });
  }
}
