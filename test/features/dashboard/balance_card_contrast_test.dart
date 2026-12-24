import 'dart:typed_data';

import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/domain/calculators/balance.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:trakki/shared/widgets/cards/app_card.dart';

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

  const ordinary = Balance(income: Money(1400000), expenses: Money(176000));
  const long = Balance(income: Money(98765432), expenses: Money(188888887));
  const boundary = Key('boundary');

  // The longest date range: it names both years.
  final period = BudgetPeriod.fromKey('2026-12', 16);

  /// The card's background with nothing on it: the same layout, with empty
  /// boxes in place of the header and the body.
  Future<(ByteData, Size)> drawBackground(
    WidgetTester tester,
    double width,
    Size header,
    Size body,
  ) async {
    await pumpInApp(
      tester,
      RepaintBoundary(
        key: boundary,
        child: SizedBox(
          width: width,
          child: AppCard(
            prominent: true,
            padding: EdgeInsets.zero,
            child: BalanceCardLayout(
              header: SizedBox(height: header.height),
              body: SizedBox(height: body.height),
            ),
          ),
        ),
      ),
    );
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundary),
    );
    final pixels = await tester.runAsync(() async {
      final image = await render.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    return (pixels!, render.size);
  }

  for (final phone in [320.0, 360.0]) {
    for (final scale in [1.0, 2.0]) {
      for (final (name, balance) in [('ordinary', ordinary), ('long', long)]) {
        testWidgets('$name amounts at ${scale}x text on a $phone dp phone', (
          tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(phone, 900);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final width = phone - AppSpacing.screenPadding * 2;
          await pumpInApp(
            tester,
            SizedBox(
              width: width,
              child: BalanceCard(
                balance: balance,
                period: period,
                formatter: const MoneyFormatter(),
              ),
            ),
          );
          expect(tester.takeException(), isNull);

          final card = tester.getRect(find.byType(BalanceCard));
          final layout = tester.widget<BalanceCardLayout>(
            find.byType(BalanceCardLayout),
          );
          final header = tester.getSize(find.byWidget(layout.header));
          final body = tester.getSize(find.byWidget(layout.body));

          // Icons are drawn as text, so this covers them too. The corners
          // are taken after any shrinking to fit.
          final content = <String, Rect>{};
          final paragraphs = find.descendant(
            of: find.byType(BalanceCard),
            matching: find.byType(RichText),
          );
          for (final element in paragraphs.evaluate()) {
            final text = element.renderObject! as RenderParagraph;
            expect(text.text.style!.color, AppColors.onPrimary);
            content['${content.length} ${text.text.toPlainText()}'] =
                Rect.fromPoints(
                  text.localToGlobal(Offset.zero),
                  text.localToGlobal(text.size.bottomRight(Offset.zero)),
                ).shift(-card.topLeft);
          }
          // 7 texts, 2 icons, and the warning icon when below zero.
          expect(content, hasLength(balance.isBelowZero ? 10 : 9));

          final (pixels, size) = await drawBackground(
            tester,
            width,
            header,
            body,
          );
          expect(size, card.size, reason: 'the same card, without content');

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
          final corner = at(size.width.ceil() - 20, 6);
          expect(
            contrast(AppColors.onPrimary, corner),
            lessThan(minTextContrast - 1),
          );
        });
      }
    }
  }
}
