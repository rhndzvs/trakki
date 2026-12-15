import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_progress_bar.dart';

import '../widget_harness.dart';

void main() {
  Future<double> fillWidth(WidgetTester tester, int? basisPoints) async {
    await pumpInApp(
      tester,
      SizedBox(
        width: 200,
        child: AppProgressBar(
          basisPoints: basisPoints,
          color: AppColors.success,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fill = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == AppColors.success,
    );
    return fill.evaluate().isEmpty ? 0 : tester.getSize(fill).width;
  }

  testWidgets('track is Level 2 and the fill uses the given color', (
    tester,
  ) async {
    expect(await fillWidth(tester, 5000), 100);
    expect(
      find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == AppColors.surface2,
      ),
      findsOneWidget,
    );
  });

  testWidgets('fill stops at 100% and never goes below 0%', (tester) async {
    expect(await fillWidth(tester, 13000), 200);
    expect(await fillWidth(tester, -500), 0);
  });

  testWidgets('null progress shows an empty track', (tester) async {
    expect(await fillWidth(tester, null), 0);
  });

  testWidgets('announces the clamped percent', (tester) async {
    await pumpInApp(
      tester,
      const AppProgressBar(
        basisPoints: 9050,
        color: AppColors.warning,
        semanticLabel: 'Wants',
      ),
    );
    expect(
      tester.getSemantics(find.byType(AppProgressBar)),
      isSemantics(label: 'Wants', value: '90%'),
    );
  });
}
