import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_theme.dart';

import '../../support/contrast.dart';

/// The colors of DESIGN.md sections 2 and 5: readable text, visible inputs,
/// and one gradient.
void main() {
  const surfaces = {
    'surface0': AppColors.surface0,
    'surface1': AppColors.surface1,
    'surface2': AppColors.surface2,
  };

  void expectReadable(String name, Color text, Color background) => expect(
    contrast(text, background),
    greaterThanOrEqualTo(minTextContrast),
    reason: name,
  );

  test('text is readable on every surface', () {
    for (final MapEntry(:key, :value) in surfaces.entries) {
      expectReadable('textPrimary on $key', AppColors.textPrimary, value);
      expectReadable('textSecondary on $key', AppColors.textSecondary, value);
      expectReadable('success on $key', AppColors.success, value);
    }
    expectReadable(
      'success on successContainer',
      AppColors.success,
      AppColors.successContainer,
    );
  });

  test('pink text and text on pink are readable', () {
    // Text buttons sit on the screen and on cards, never on surface2.
    expectReadable('on surface0', AppColors.primary, AppColors.surface0);
    expectReadable('on surface1', AppColors.primary, AppColors.surface1);
    expectReadable('on primary', AppColors.onPrimary, AppColors.primary);
    expectReadable(
      'on primaryContainer',
      AppColors.onPrimaryContainer,
      AppColors.primaryContainer,
    );
  });

  test('the surfaces are neutral greys, not pink', () {
    for (final MapEntry(:key, :value) in {
      ...surfaces,
      'outline': AppColors.outline,
      'textPrimary': AppColors.textPrimary,
      'scrim': AppColors.scrim,
    }.entries) {
      expect(value.r, value.g, reason: key);
      expect(value.b, greaterThanOrEqualTo(value.r), reason: key);
    }
  });

  test('white inputs have a line around them, pink while focused', () {
    final inputs = AppTheme.light.inputDecorationTheme;
    for (final border in [
      inputs.enabledBorder,
      inputs.disabledBorder,
      inputs.errorBorder,
    ]) {
      expect(border!.borderSide.color, AppColors.textDisabled);
      expect(border.borderSide.width, AppStroke.hairline);
    }
    expect(inputs.focusedBorder!.borderSide.color, AppColors.primary);
    expect(inputs.focusedBorder!.borderSide.width, AppStroke.thin);
    expectReadable('hint', inputs.hintStyle!.color!, AppColors.surfaceInput);
  });

  test("the Balance card's gradient is the only one in the app", () {
    final using = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where(
          (f) => f.readAsStringSync().contains(
            RegExp(r'\b(Linear|Radial|Sweep)Gradient\('),
          ),
        )
        .map((f) => f.uri.pathSegments.last);
    expect(using, ['app_gradients.dart']);
  });
}
