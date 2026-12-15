import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icon.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/category_icon.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the category icon in its category color', (tester) async {
    await pumpInApp(
      tester,
      const CategoryIcon(iconKey: 'bus', colorKey: 'sky'),
    );
    final icon = tester.widget<AppIcon>(find.byType(AppIcon));
    expect(icon.icon, AppIcons.bus);
    expect(icon.color, CategoryColors.fromKey('sky'));
  });

  testWidgets('unknown keys fall back instead of crashing', (tester) async {
    await pumpInApp(
      tester,
      const CategoryIcon(iconKey: 'nope', colorKey: 'nope'),
    );
    expect(find.byIcon(AppIcons.dotsThree), findsOneWidget);
  });

  testWidgets('custom: any icon and color', (tester) async {
    await pumpInApp(
      tester,
      const CategoryIcon.custom(icon: AppIcons.coins, color: AppColors.primary),
    );
    expect(
      tester.widget<AppIcon>(find.byType(AppIcon)).color,
      AppColors.primary,
    );
  });
}
