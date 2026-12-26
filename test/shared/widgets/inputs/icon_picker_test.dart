import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/domain/models/category_style_keys.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/icon_picker.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('offers all 16 icons and marks the selected one', (tester) async {
    final picked = <String>[];
    await pumpInApp(tester, IconPicker(selected: 'bus', onChanged: picked.add));

    for (final key in CategoryIconKeys.all) {
      expect(find.byIcon(AppIcons.forCategoryKey(key)), findsOneWidget);
    }
    // The check is the second signal, not color alone.
    expect(find.byIcon(AppIcons.checkCircleFill), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Bus')),
      isSemantics(label: 'Bus', isSelected: true, isButton: true),
    );

    await tester.tap(find.byIcon(AppIcons.heart));
    expect(picked, ['heart']);
  });

  testWidgets('offers other icons when given', (tester) async {
    final picked = <String>[];
    await pumpInApp(
      tester,
      IconPicker(
        icons: AppIcons.accountByKey,
        selected: 'wallet',
        onChanged: picked.add,
      ),
    );
    expect(find.byIcon(AppIcons.bus), findsNothing);
    await tester.tap(find.byIcon(AppIcons.bank));
    expect(picked, ['bank']);
  });

  testWidgets('each choice is a 48 dp target with a readable name', (
    tester,
  ) async {
    await pumpInApp(tester, IconPicker(selected: 'bus', onChanged: (_) {}));
    final target = find.bySemanticsLabel('Game controller');
    expect(target, findsOneWidget);
    expect(tester.getSize(target), const Size(48, 48));
  });
}
