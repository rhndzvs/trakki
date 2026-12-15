import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/percent_field.dart';

import '../widget_harness.dart';

void main() {
  Future<List<int?>> pumpPercent(WidgetTester tester, {int? value}) async {
    final reported = <int?>[];
    await pumpInApp(
      tester,
      PercentField(label: 'Percent', value: value, onChanged: reported.add),
    );
    return reported;
  }

  testWidgets('editable look with a % suffix', (tester) async {
    await pumpPercent(tester, value: 3050);

    expect(find.text('30.5'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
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

  testWidgets('reports basis points with up to two decimals', (tester) async {
    final reported = await pumpPercent(tester);

    await tester.enterText(find.byType(TextField), '30');
    await tester.enterText(find.byType(TextField), '30.5');
    await tester.enterText(find.byType(TextField), '30.25');
    expect(reported, [3000, 3050, 3025]);
  });

  testWidgets('a third decimal and letters are refused as typed', (
    tester,
  ) async {
    await pumpPercent(tester);

    await tester.enterText(find.byType(TextField), '30.25');
    await tester.enterText(find.byType(TextField), '30.255');
    expect(find.text('30.25'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '3a');
    expect(find.text('3a'), findsNothing);
  });

  testWidgets('above 100 or empty shows an error and reports null', (
    tester,
  ) async {
    final reported = await pumpPercent(tester, value: 2000);

    await tester.enterText(find.byType(TextField), '101');
    await tester.pump();
    expect(find.text('Enter a percent from 0 to 100.'), findsOneWidget);
    expect(reported.last, isNull);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('Enter a percent from 0 to 100.'), findsOneWidget);
  });

  testWidgets('a new saved value does not overwrite typing', (tester) async {
    final data = ValueNotifier<int?>(2000);
    addTearDown(data.dispose);
    await pumpInApp(
      tester,
      ValueListenableBuilder<int?>(
        valueListenable: data,
        builder: (context, value, _) =>
            PercentField(label: 'Percent', value: value, onChanged: (_) {}),
      ),
    );

    await tester.enterText(find.byType(TextField), '2');
    data.value = 4500;
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('45'), findsNothing);
  });
}
