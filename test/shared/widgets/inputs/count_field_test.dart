import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/count_field.dart';

import '../widget_harness.dart';

void main() {
  Future<List<int>> pumpCount(WidgetTester tester, {int? value = 20}) async {
    final reported = <int>[];
    await pumpInApp(
      tester,
      CountField(
        label: 'Workdays',
        value: value,
        max: 31,
        onChanged: reported.add,
      ),
    );
    return reported;
  }

  testWidgets('editable look: white fill and pencil icon', (tester) async {
    await pumpCount(tester);

    expect(find.text('Workdays'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.byIcon(AppIcons.pencilSimple), findsOneWidget);
    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    final theme = Theme.of(tester.element(find.byType(InputDecorator)));
    expect(
      decorator.decoration.fillColor ?? theme.inputDecorationTheme.fillColor,
      AppColors.surfaceInput,
    );
  });

  testWidgets('reports a typed number as an int', (tester) async {
    final reported = await pumpCount(tester);

    await tester.enterText(find.byType(TextField), '18');
    expect(reported, [18]);
  });

  testWidgets('empty or out of range shows an error and reports nothing', (
    tester,
  ) async {
    final reported = await pumpCount(tester);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('Enter a number.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '45');
    await tester.pump();
    expect(find.text('Enter a number from 0 to 31.'), findsOneWidget);
    expect(reported, isEmpty);
  });

  testWidgets('reports validity on every edit, and true after a step', (
    tester,
  ) async {
    final validity = <bool>[];
    final reported = <int>[];
    await pumpInApp(
      tester,
      CountField(
        label: 'Workdays',
        value: 20,
        max: 31,
        onChanged: reported.add,
        onValidityChanged: validity.add,
      ),
    );

    await tester.enterText(find.byType(TextField), '5');
    await tester.enterText(find.byType(TextField), '40');
    await tester.enterText(find.byType(TextField), '');
    // Typing the saved number back is valid, though nothing changed.
    await tester.enterText(find.byType(TextField), '20');
    expect(validity, [true, false, false, true]);
    expect(reported, [5]);

    await tester.tap(find.byTooltip('More workdays'));
    expect(validity.last, isTrue);
    expect(reported, [5, 21]);
  });

  testWidgets('letters are refused as they are typed', (tester) async {
    await pumpCount(tester);

    await tester.enterText(find.byType(TextField), '2a');
    expect(find.text('2a'), findsNothing);
  });

  testWidgets('minus and plus step from the saved value', (tester) async {
    final reported = await pumpCount(tester);

    await tester.tap(find.byTooltip('More workdays'));
    await tester.tap(find.byTooltip('Fewer workdays'));
    expect(reported, [21, 19]);
  });

  testWidgets('buttons are disabled at the limits', (tester) async {
    await pumpCount(tester, value: 31);
    IconButton button(String tip) => tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip(tip), matching: find.byType(IconButton)),
    );
    expect(button('More workdays').onPressed, isNull);
    expect(button('Fewer workdays').onPressed, isNotNull);

    await pumpCount(tester, value: 0);
    expect(button('Fewer workdays').onPressed, isNull);
  });

  testWidgets('empty value starts blank without an error; plus gives 1', (
    tester,
  ) async {
    final reported = await pumpCount(tester, value: null);

    expect(find.text('Enter a number.'), findsNothing);
    await tester.tap(find.byTooltip('More workdays'));
    expect(reported, [1]);
  });
}
