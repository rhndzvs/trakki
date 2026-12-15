import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/feedback/warning_banner.dart';

import '../widget_harness.dart';

Color? _background(WidgetTester tester) {
  final box = tester.widget<Container>(
    find.descendant(
      of: find.byType(WarningBanner),
      matching: find.byType(Container),
    ),
  );
  return (box.decoration! as BoxDecoration).color;
}

void main() {
  testWidgets('danger shows an icon, the text, and the danger container', (
    tester,
  ) async {
    await pumpInApp(tester, const WarningBanner(message: 'Over by ₱320.00'));

    expect(find.text('Over by ₱320.00'), findsOneWidget);
    expect(find.byIcon(AppIcons.warningOctagon), findsOneWidget);
    expect(_background(tester), AppColors.dangerContainer);
  });

  testWidgets('warning uses the warning icon and container', (tester) async {
    await pumpInApp(
      tester,
      const WarningBanner(message: '90% used', tone: WarningBannerTone.warning),
    );

    expect(find.byIcon(AppIcons.warning), findsOneWidget);
    expect(_background(tester), AppColors.warningContainer);
  });
}
