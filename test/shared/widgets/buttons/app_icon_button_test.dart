import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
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

  testWidgets('the dot shows only when asked for and moves nothing', (
    tester,
  ) async {
    final dot = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration ==
              const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
    );
    Future<Rect> iconWith({required bool showDot}) async {
      await pumpInApp(
        tester,
        AppIconButton(
          icon: AppIcons.bell,
          semanticLabel: 'Notifications',
          showDot: showDot,
          onPressed: () {},
        ),
      );
      return tester.getRect(find.byIcon(AppIcons.bell));
    }

    final plain = await iconWith(showDot: false);
    expect(dot, findsNothing);
    expect(await iconWith(showDot: true), plain);
    expect(tester.getSize(dot), const Size.square(AppSpacing.badgeDot));
    expect(tester.getRect(dot).topRight, plain.topRight);
  });

  testWidgets('circled: a 40 dp grey circle in a 48 dp target', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppIconButton(
        icon: AppIcons.bell,
        semanticLabel: 'Notifications',
        circled: true,
        showDot: true,
        onPressed: () => taps++,
      ),
    );

    final button = tester.getRect(find.byType(AppIconButton));
    expect(button.size, const Size.square(AppSpacing.minTouchTarget));
    final circle = find.descendant(
      of: find.byType(AppIconButton),
      matching: find.byType(Material),
    );
    expect(tester.getSize(circle), const Size.square(AppSpacing.circleButton));
    expect(tester.getCenter(circle), button.center);
    expect(tester.widget<Material>(circle).color, AppColors.surface2);
    expect(tester.getCenter(find.byIcon(AppIcons.bell)), button.center);

    // Beside the circle, still inside the target.
    await tester.tapAt(button.centerLeft + const Offset(2, 0));
    expect(taps, 1);
  });

  testWidgets('iconStart moves only the icon, and the target stays 48 dp', (
    tester,
  ) async {
    var taps = 0;
    Future<(Rect, Rect)> rectsWith(double? iconStart) async {
      await pumpInApp(
        tester,
        AppIconButton(
          icon: AppIcons.caretLeft,
          semanticLabel: 'Back',
          iconStart: iconStart,
          onPressed: () => taps++,
        ),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byType(AppIconButton)),
        tester.getRect(find.byIcon(AppIcons.caretLeft)),
      );
    }

    final (plainButton, plainIcon) = await rectsWith(null);
    expect(plainIcon.center, plainButton.center);

    final (button, icon) = await rectsWith(AppSpacing.sm);
    expect(button, plainButton);
    expect(button.size, const Size.square(AppSpacing.minTouchTarget));
    expect(icon.left - button.left, AppSpacing.sm);
    expect(icon.center.dy, button.center.dy);
    expect(icon.size, plainIcon.size);

    await tester.tapAt(button.centerRight - const Offset(2, 0));
    expect(taps, 1);
  });
}
