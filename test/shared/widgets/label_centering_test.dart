import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/status_chip.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/inputs/app_segmented_control.dart';

import '../../support/app_test_cleanup.dart';

/// Labels inside buttons and pills must look vertically centered: for
/// letters without descenders, the empty space above the tallest letter and
/// below the baseline differ by at most 1 logical pixel (DESIGN.md section
/// 8). Measured on real pixels, with the bundled font.
void main() {
  // Tests normally use a stand-in font with square glyphs. Centering depends
  // on the real font's metrics, so load Plus Jakarta Sans.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  const tolerance = 1.0;
  const scales = [1.0, 1.3];

  for (final scale in scales) {
    testWidgets('AppButton labels are centered at text scale $scale', (
      tester,
    ) async {
      for (final variant in AppButtonVariant.values) {
        for (final label in ['Continue', 'Save', 'Add']) {
          for (final withIcon in [false, true]) {
            final gaps = await _measure(
              tester,
              AppButton(
                label: label,
                onPressed: () {},
                variant: variant,
                icon: withIcon ? AppIcons.plus : null,
              ),
              label: label,
              box: find.byType(TextButton),
              scale: scale,
            );
            expect(
              gaps.difference,
              lessThanOrEqualTo(tolerance),
              reason: '${variant.name} "$label" icon=$withIcon: $gaps',
            );
            expect(gaps.boxHeight, 48);
          }
        }
        final loading = await _measure(
          tester,
          AppButton(
            label: 'Save',
            onPressed: () {},
            variant: variant,
            isLoading: true,
          ),
          label: 'Save',
          box: find.byType(TextButton),
          scale: scale,
        );
        expect(
          loading.difference,
          lessThanOrEqualTo(tolerance),
          reason: '${variant.name} loading: $loading',
        );
        expect(loading.boxHeight, 48);
      }
    });

    testWidgets('chip, segment, and status labels are centered at text '
        'scale $scale', (tester) async {
      for (final selected in [false, true]) {
        final chip = await _measure(
          tester,
          AppChoiceChip(label: 'Income', selected: selected, onSelected: () {}),
          label: 'Income',
          box: find.byType(AppChoiceChip),
          scale: scale,
        );
        expect(
          chip.difference,
          lessThanOrEqualTo(tolerance),
          reason: 'chip selected=$selected: $chip',
        );
      }

      final segment = await _measure(
        tester,
        SizedBox(
          width: 300,
          child: AppSegmentedControl<int>(
            segments: const [
              AppSegment(value: 0, label: 'Percent'),
              AppSegment(value: 1, label: 'Fixed'),
            ],
            selected: 0,
            onChanged: (_) {},
          ),
        ),
        label: 'Percent',
        box: find.byType(AppSegmentedControl<int>),
        scale: scale,
      );
      expect(
        segment.difference,
        lessThanOrEqualTo(tolerance),
        reason: 'segment: $segment',
      );

      for (final status in [CategoryStatus.ok, null]) {
        final chip = await _measure(
          tester,
          StatusChip(label: 'On track', status: status),
          label: 'On track',
          box: find.byType(StatusChip),
          scale: scale,
        );
        expect(
          chip.difference,
          lessThanOrEqualTo(tolerance),
          reason: 'status $status: $chip',
        );
      }
    });
  }

  testWidgets('the loading spinner keeps the button size', (tester) async {
    Future<Size> sizeOf({required bool isLoading}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: AppButton(
                label: 'Save',
                onPressed: () {},
                isLoading: isLoading,
                icon: AppIcons.plus,
              ),
            ),
          ),
        ),
      );
      unmountOnTearDown(tester);
      await tester.pump();
      return tester.getSize(find.byType(AppButton));
    }

    final idle = await sizeOf(isLoading: false);
    final loading = await sizeOf(isLoading: true);
    expect(loading, idle);
    expect(idle.height, 48);
  });
}

const double _pixelRatio = 3;

/// Empty space above and below the ink of [label], inside [box], in logical
/// pixels.
class _Gaps {
  const _Gaps(this.above, this.below, this.boxHeight);

  final double above;
  final double below;
  final double boxHeight;

  double get difference => (above - below).abs();

  @override
  String toString() =>
      'above ${above.toStringAsFixed(2)}, below ${below.toStringAsFixed(2)}';
}

Future<_Gaps> _measure(
  WidgetTester tester,
  Widget child, {
  required String label,
  required Finder box,
  required double scale,
}) async {
  final boundaryKey = GlobalKey();
  tester.view.physicalSize = const Size(400, 300) * _pixelRatio;
  tester.view.devicePixelRatio = _pixelRatio;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: Center(
            child: RepaintBoundary(key: boundaryKey, child: child),
          ),
        ),
      ),
    ),
  );
  unmountOnTearDown(tester);
  // One frame only: the loading spinner animates forever.
  await tester.pump();

  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final origin = boundary.localToGlobal(Offset.zero);
  final boxRect = tester.getRect(box).shift(-origin);
  final paragraph = tester.renderObject<RenderParagraph>(
    find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText() == label,
    ),
  );
  final labelRect = (paragraph.localToGlobal(Offset.zero) & paragraph.size)
      .shift(-origin);

  final (pixels, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final data = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (data!, width);
  }))!;

  // RGBA bytes, read as one big-endian integer: 0xRRGGBBAA.
  int pixel(int x, int y) => pixels.getUint32((y * width + x) * 4);
  int distance(int a, int b) {
    var sum = 0;
    for (var shift = 8; shift < 32; shift += 8) {
      sum += (((a >> shift) & 0xFF) - ((b >> shift) & 0xFF)).abs();
    }
    return sum;
  }

  // Only the label's own columns count, so an icon or spinner beside it
  // does not. The background is sampled just left of the label.
  final left = (labelRect.left * _pixelRatio).round() + 1;
  final right = (labelRect.right * _pixelRatio).round() - 1;
  final top = (boxRect.top * _pixelRatio).round();
  final bottom = (boxRect.bottom * _pixelRatio).round();
  final background = pixel(left - 3, (boxRect.center.dy * _pixelRatio).round());

  int? firstInk;
  int? lastInk;
  for (var y = top; y < bottom; y++) {
    for (var x = left; x <= right; x++) {
      final p = pixel(x, y);
      // Fully opaque pixels only: the pill's rounded, antialiased ends are
      // not ink.
      if ((p & 0xFF) == 0xFF && distance(p, background) > 60) {
        firstInk ??= y;
        lastInk = y;
        break;
      }
    }
  }
  expect(firstInk, isNotNull, reason: 'no ink found for "$label"');

  return _Gaps(
    (firstInk! - top) / _pixelRatio,
    (bottom - lastInk! - 1) / _pixelRatio,
    boxRect.height,
  );
}
