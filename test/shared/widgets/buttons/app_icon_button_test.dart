import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/shared/widgets/buttons/app_icon_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('has a 48 dp target, a label, and calls onPressed', (
    tester,
  ) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppIconButton(
        icon: AppIcons.caretLeft,
        semanticLabel: 'Back',
        onPressed: () => taps++,
      ),
    );

    final size = tester.getSize(find.byType(AppIconButton));
    expect(size.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    expect(find.byTooltip('Back'), findsOneWidget);

    await tester.tap(find.byType(AppIconButton));
    expect(taps, 1);
  });
}
