import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/domain/models/category_style_keys.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/color_picker.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('offers all 8 colors, the selected one with a check', (
    tester,
  ) async {
    final picked = <String>[];
    await pumpInApp(
      tester,
      ColorPicker(selected: 'sky', onChanged: picked.add),
    );

    for (final key in CategoryColorKeys.all) {
      expect(find.bySemanticsLabel(ColorPicker.nameOf(key)), findsOneWidget);
    }
    // Selection is shown by a check mark, never by color alone.
    expect(find.byIcon(AppIcons.checkCircleFill), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sky')),
      isSemantics(label: 'Sky', isSelected: true, isButton: true),
    );

    await tester.tap(find.bySemanticsLabel('Gold'));
    expect(picked, ['gold']);
  });

  testWidgets('swatches are 48 dp targets', (tester) async {
    await pumpInApp(tester, ColorPicker(selected: 'sky', onChanged: (_) {}));
    expect(tester.getSize(find.bySemanticsLabel('Plum')), const Size(48, 48));
  });
}
