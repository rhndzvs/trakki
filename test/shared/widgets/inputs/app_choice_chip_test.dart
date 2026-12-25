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

  testWidgets('selected: primary fill, white text and a check, announced', (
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
    expect(find.byIcon(AppIcons.checkCircleFill), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(AppChoiceChip)),
      isSemantics(label: 'Wants', isSelected: true, isButton: true),
    );
  });

  testWidgets('unselected: shows its leading icon, reports taps, 48 dp', (
    tester,
  ) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppChoiceChip(
        label: 'Wants',
        selected: false,
        leading: const AppIcon(AppIcons.shoppingBag),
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
    expect(find.byIcon(AppIcons.checkCircleFill), findsNothing);
    expect(find.byIcon(AppIcons.shoppingBag), findsOneWidget);
    await tester.tap(find.text('Wants'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(AppChoiceChip)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
