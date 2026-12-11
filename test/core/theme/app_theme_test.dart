import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_text_styles.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/core/theme/app_theme.dart';
import 'package:trakki/core/widgets/section_card.dart';
import 'package:trakki/features/onboarding/presentation/split_preview.dart';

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

  group('cards are borderless', () {
    final card = AppTheme.light().cardTheme;

    test('radius 20 and no border', () {
      final shape = card.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(20));
      expect(shape.side, BorderSide.none);
    });

    test('a very soft, neutral shadow with no tint', () {
      expect(card.elevation, inInclusiveRange(0.5, 1));
      final shadow = card.shadowColor!;
      // Neutral slate: blue only slightly above red and green, never a hue
      // of its own, and well under full strength.
      expect(shadow, AppColors.cardShadow);
      expect(shadow.a, lessThanOrEqualTo(0.5));
      expect(shadow.b - shadow.r, lessThan(0.25));
      expect(card.surfaceTintColor, Colors.transparent);
    });
  });

  // Outlines are for editable fields and focus rings only, and those come
  // from the input theme. Any other hardcoded border would show up here.
  test('no widget outside the theme draws its own border', () {
    final offenders = <String>[];
    final pattern = RegExp(r'Border\.all\(|BorderSide\(|side:\s');
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll(r'\', '/');
      if (path.endsWith('.g.dart') || path == 'lib/core/theme/app_theme.dart') {
        continue;
      }
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('in the theme, borders belong to input fields only', () {
    final source = File('lib/core/theme/app_theme.dart').readAsStringSync();
    final start = source.indexOf('inputDecorationTheme');
    final end = source.indexOf('filledButtonTheme');
    expect(start, greaterThan(-1));
    final outside = source.substring(0, start) + source.substring(end);
    expect(outside, isNot(contains('BorderSide(')));
  });

  test(
    'the hero figure is larger than KPI figures and uses tabular digits',
    () {
      expect(
        AppTextStyles.heroValue.fontSize,
        greaterThan(AppTextStyles.kpiValue.fontSize!),
      );
      expect(
        AppTextStyles.heroValue.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    },
  );

  test('sheets use the white surface, so muted text keeps its contrast', () {
    final sheet = AppTheme.light().bottomSheetTheme;
    expect(sheet.backgroundColor, AppColors.surface);
    expect(sheet.modalBackgroundColor, AppColors.surface);
  });

  testWidgets('shared cards paint no border and a soft neutral shadow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                SectionCard(title: 'Section', children: [Text('Body')]),
                SplitPreview(),
              ],
            ),
          ),
        ),
      ),
    );
    final cards = find.byType(Card);
    expect(cards, findsNWidgets(2));
    for (final element in cards.evaluate()) {
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byWidget(element.widget),
              matching: find.byType(Material),
            )
            .first,
      );
      final shape = material.shape! as RoundedRectangleBorder;
      expect(shape.side, BorderSide.none);
      expect(material.shadowColor, AppColors.cardShadow);
      expect(material.elevation, AppTheme.light().cardTheme.elevation);
    }
  });
}
