import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/shared/widgets/navigation/app_page_indicator.dart';

import '../widget_harness.dart';

void main() {
  /// Each dot's drawn size, without the gap around it.
  List<Size> dotSizes(WidgetTester tester) => tester
      .widgetList(find.byType(AnimatedContainer))
      .map(
        (w) =>
            tester.getSize(find.byWidget(w)) -
                const Offset(AppSpacing.xs * 2, 0)
            as Size,
      )
      .toList();

  List<Color?> dotColors(WidgetTester tester) => tester
      .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
      .map((w) => (w.decoration! as BoxDecoration).color)
      .toList();

  testWidgets('the current page is a wider primary pill and is announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, const AppPageIndicator(current: 1, count: 3));
    await tester.pump(const Duration(milliseconds: 300));

    expect(dotSizes(tester), const [
      Size(AppSpacing.pageDot, AppSpacing.pageDot),
      Size(AppSpacing.pageDotActive, AppSpacing.pageDot),
      Size(AppSpacing.pageDot, AppSpacing.pageDot),
    ]);
    expect(dotColors(tester), const [
      AppColors.primarySoft,
      AppColors.primary,
      AppColors.primarySoft,
    ]);
    expect(find.bySemanticsLabel('Page 2 of 3'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('animates the width, unless reduce motion is on', (
    tester,
  ) async {
    await pumpInApp(tester, const AppPageIndicator(current: 0, count: 3));
    await pumpInApp(tester, const AppPageIndicator(current: 1, count: 3));
    await tester.pump(const Duration(milliseconds: 100));
    final midway = dotSizes(tester)[1].width;
    expect(midway, greaterThan(AppSpacing.pageDot));
    expect(midway, lessThan(AppSpacing.pageDotActive));
    await tester.pump(const Duration(milliseconds: 200));
    expect(dotSizes(tester)[1].width, AppSpacing.pageDotActive);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpInApp(tester, const AppPageIndicator(current: 2, count: 3));
    await tester.pump();
    expect(dotSizes(tester)[2].width, AppSpacing.pageDotActive);
    expect(dotSizes(tester)[1].width, AppSpacing.pageDot);
  });
}
