import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_gradients.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/domain/calculators/balance.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';

import '../../shared/widgets/widget_harness.dart';
import '../../support/contrast.dart';

/// White text is not readable on the light end of the Balance card's
/// gradient. This draws the card's real background and checks every pixel
/// behind its text and icons (DESIGN.md section 5).
void main() {
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  const change = Money(120000);
  const cases = [
    (
      'ordinary',
      Balance(
        total: Money(1224000),
        change: change,
        income: Money(1400000),
        expenses: Money(176000),
      ),
    ),
    (
      'no pill',
      Balance(
        total: Money(1224000),
        income: Money(1400000),
        expenses: Money(176000),
      ),
    ),
    ('no accounts', Balance(income: Money(1400000), expenses: Money(176000))),
    (
      'long',
      Balance(
        total: Money(86419754),
        change: change,
        income: Money(98765432),
        expenses: Money(12345678),
      ),
    ),
    (
      'long, below zero',
      Balance(
        total: Money(-90123455),
        change: Money(-90123455),
        income: Money(98765432),
        expenses: Money(188888887),
      ),
    ),
    (
      'very long',
      Balance(
        total: Money(98765432095),
        change: change,
        income: Money(98765432100),
        expenses: Money(5),
      ),
    ),
  ];

  /// The card's background with nothing on it, from the painter of the card
  /// on screen, so the shine is where the real content puts it.
  Future<ByteData> drawBackground(
    WidgetTester tester,
    BalanceShinePainter shine,
    Size size,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final card = Offset.zero & size;
    canvas.drawRect(
      card,
      Paint()..shader = AppGradients.base.createShader(card),
    );
    shine.paint(canvas, size);
    final picture = recorder.endRecording();
    final pixels = await tester.runAsync(() async {
      final image = await picture.toImage(
        size.width.ceil(),
        size.height.ceil(),
      );
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    picture.dispose();
    return pixels!;
  }

  for (final phone in [320.0, 360.0, 412.0]) {
    for (final scale in [1.0, 2.0]) {
      for (final (name, balance) in cases) {
        testWidgets('$name amounts at ${scale}x text on a $phone dp phone', (
          tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(phone, 900);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await pumpInApp(
            tester,
            SizedBox(
              width: phone - AppSpacing.screenPadding * 2,
              child: BalanceCard(
                balance: balance,
                formatter: const MoneyFormatter(),
                onTap: () {},
              ),
            ),
          );
          expect(tester.takeException(), isNull);

          final card = tester.getRect(find.byType(BalanceCard));
          final shine = tester
              .widgetList<CustomPaint>(
                find.descendant(
                  of: find.byType(BalanceCard),
                  matching: find.byType(CustomPaint),
                ),
              )
              .map((p) => p.painter)
              .whereType<BalanceShinePainter>()
              .single;

          // Icons are drawn as text, so this covers them too. The corners
          // are taken after any shrinking to fit. The pill has its own
          // background.
          final inPill = find
              .descendant(
                of: find.byType(BalancePill),
                matching: find.byType(RichText),
              )
              .evaluate()
              .toSet();
          final content = <String, Rect>{};
          final paragraphs = find.descendant(
            of: find.byType(BalanceCard),
            matching: find.byType(RichText),
          );
          for (final element in paragraphs.evaluate()) {
            final text = element.renderObject! as RenderParagraph;
            if (inPill.contains(element)) {
              expect(text.text.style!.color, AppColors.primary);
              continue;
            }
            expect(text.text.style!.color, AppColors.onPrimary);
            content['${content.length} ${text.text.toPlainText()}'] =
                Rect.fromPoints(
                  text.localToGlobal(Offset.zero),
                  text.localToGlobal(text.size.bottomRight(Offset.zero)),
                ).shift(-card.topLeft);
          }
          // 6 texts, 2 icons, and the warning icon when below zero.
          expect(content, hasLength(balance.isBelowZero ? 9 : 8));
          expect(inPill, hasLength(balance.change.isZero ? 0 : 1));

          final size = card.size;
          final pixels = await drawBackground(tester, shine, size);
          Color at(int x, int y) {
            final offset = (y * size.width.ceil() + x) * 4;
            return Color.fromARGB(
              255,
              pixels.getUint8(offset),
              pixels.getUint8(offset + 1),
              pixels.getUint8(offset + 2),
            );
          }

          for (final MapEntry(key: label, value: rect) in content.entries) {
            var worst = double.infinity;
            for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
              for (var x = rect.left.floor(); x < rect.right.ceil(); x++) {
                final here = contrast(AppColors.onPrimary, at(x, y));
                worst = here < worst ? here : worst;
              }
            }
            expect(worst, greaterThanOrEqualTo(minTextContrast), reason: label);
          }

          // The shine is really there, and really too light for text.
          expect(
            contrast(AppColors.onPrimary, at(size.width.ceil() - 12, 6)),
            lessThan(minTextContrast - 1),
          );
          // With everyday amounts, its light part and fade together cover
          // about half the card.
          if (name == 'ordinary' && scale == 1) {
            final whole = AppGradients.glowSquare(
              Offset.zero,
              shine.reach(size),
            );
            expect(whole.width / 2, greaterThan(size.width / 2));
          }
        });
      }
    }
  }

  test('the pill is readable', () {
    expect(
      contrast(AppColors.primary, AppColors.onPrimary),
      greaterThanOrEqualTo(minTextContrast),
    );
  });
}
