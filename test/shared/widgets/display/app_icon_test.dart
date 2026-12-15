import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/shared/widgets/display/app_icon.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('defaults to the standard size', (tester) async {
    await pumpInApp(tester, const AppIcon(AppIcons.piggyBank));

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, AppIcons.piggyBank);
    expect(icon.size, AppIconSize.standard);
  });

  testWidgets('passes size, color, and semantic label through', (tester) async {
    await pumpInApp(
      tester,
      const AppIcon(
        AppIcons.bus,
        size: AppIconSize.large,
        color: AppColors.primary,
        semanticLabel: 'Commute',
      ),
    );

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, AppIconSize.large);
    expect(icon.color, AppColors.primary);
    expect(find.bySemanticsLabel('Commute'), findsOneWidget);
  });
}
