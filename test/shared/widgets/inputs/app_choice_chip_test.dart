import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/shared/widgets/display/app_icon.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';

import '../widget_harness.dart';

void main() {
  Material chipMaterial(WidgetTester tester) => tester.widget<Material>(
    find
        .descendant(
          of: find.byType(AppChoiceChip),
          matching: find.byType(Material),
        )
        .first,
  );

  testWidgets('selected: primary fill and white text, no check, announced', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AppChoiceChip(label: 'Wants', selected: true, onSelected: () {}),
    );

    final material = chipMaterial(tester);
    expect(material.color, AppColors.primary);
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.side, BorderSide.none);
    expect(shape.borderRadius, AppRadius.fullAll);
    expect(
      tester.widget<Text>(find.text('Wants')).style!.color,
      AppColors.onPrimary,
    );
    expect(find.byType(AppIcon), findsNothing);
    expect(
      tester.getSemantics(find.byType(AppChoiceChip)),
      isSemantics(label: 'Wants', isSelected: true, isButton: true),
    );
  });

  testWidgets('unselected: outlined, reports taps, 48 dp', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppChoiceChip(
        label: 'Wants',
        selected: false,
        onSelected: () => taps++,
      ),
    );

    // White with a line around it, so it shows on the grey screen.
    final material = chipMaterial(tester);
    expect(material.color, AppColors.surface1);
    expect(
      (material.shape! as RoundedRectangleBorder).side.color,
      AppColors.outline,
    );
    await tester.tap(find.text('Wants'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(AppChoiceChip)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('20 dp on each side, and the same size when selected', (
    tester,
  ) async {
    Future<Rect> chip({required bool selected}) async {
      await pumpInApp(
        tester,
        Center(
          child: AppChoiceChip(
            label: 'Wants',
            selected: selected,
            onSelected: () {},
          ),
        ),
      );
      final chip = tester.getRect(find.byType(AppChoiceChip));
      final label = tester.getRect(find.text('Wants'));
      expect(label.left - chip.left, 20);
      expect(chip.right - label.right, 20);
      return chip;
    }

    expect(await chip(selected: true), await chip(selected: false));
  });

  testWidgets('the icon keeps its color, and is white while selected', (
    tester,
  ) async {
    for (final selected in [false, true]) {
      await pumpInApp(
        tester,
        AppChoiceChip(
          label: 'Wants',
          selected: selected,
          icon: AppIcons.shoppingBag,
          iconColor: AppColors.danger,
          onSelected: () {},
        ),
      );
      expect(
        tester.widget<AppIcon>(find.byType(AppIcon)).color,
        selected ? AppColors.onPrimary : AppColors.danger,
      );
      expect(find.byIcon(AppIcons.shoppingBag), findsOneWidget);
    }
  });
}
