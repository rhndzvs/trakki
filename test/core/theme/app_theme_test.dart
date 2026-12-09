import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/theme/app_text_styles.dart';
import 'package:trakki/core/theme/app_theme.dart';

void main() {
  test('every theme text style uses Plus Jakarta Sans', () {
    final theme = AppTheme.light();
    for (final style in [
      theme.textTheme.headlineSmall,
      theme.textTheme.titleMedium,
      theme.textTheme.bodyLarge,
      theme.textTheme.bodyMedium,
      theme.textTheme.labelLarge,
      theme.textTheme.bodySmall,
      theme.appBarTheme.titleTextStyle,
    ]) {
      expect(style?.fontFamily, AppTextStyles.fontFamily);
    }
  });

  test('the four bundled weights and the license are in assets', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final path = 'assets/fonts/plus_jakarta_sans/PlusJakartaSans-$weight.ttf';
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(pubspec, contains(path));
    }
    expect(File('assets/fonts/plus_jakarta_sans/OFL.txt').existsSync(), isTrue);
  });
}
