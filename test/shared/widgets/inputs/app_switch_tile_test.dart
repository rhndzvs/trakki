import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/inputs/app_switch_tile.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows label, helper, and a switch; the row toggles it', (
    tester,
  ) async {
    final values = <bool>[];
    await pumpInApp(
      tester,
      AppSwitchTile(
        label: 'Add leftover to savings',
        helperText: 'Leftover money is added to your savings target.',
        value: true,
        onChanged: values.add,
      ),
    );

    expect(find.text('Add leftover to savings'), findsOneWidget);
    expect(
      find.text('Leftover money is added to your savings target.'),
      findsOneWidget,
    );
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.text('Add leftover to savings'));
    expect(values, [false]);
    expect(
      tester.getSize(find.byType(AppSwitchTile)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('null onChanged disables it', (tester) async {
    await pumpInApp(
      tester,
      const AppSwitchTile(label: 'Add leftover', value: false, onChanged: null),
    );

    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });
}
