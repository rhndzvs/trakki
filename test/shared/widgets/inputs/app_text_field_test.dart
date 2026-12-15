import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/app_text_field.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows a visible label, the initial text, and a pencil', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const AppTextField(label: 'Name', initialValue: 'Internship'),
    );

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Internship'), findsOneWidget);
    expect(find.byIcon(AppIcons.pencilSimple), findsOneWidget);
  });

  testWidgets('uses the white input fill (editable look)', (tester) async {
    await pumpInApp(tester, const AppTextField(label: 'Name'));

    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    final theme = Theme.of(tester.element(find.byType(InputDecorator)));
    final fill =
        decorator.decoration.fillColor ?? theme.inputDecorationTheme.fillColor;
    expect(fill, AppColors.surfaceInput);
  });

  testWidgets('reports typed text', (tester) async {
    final values = <String>[];
    await pumpInApp(tester, AppTextField(label: 'Name', onChanged: values.add));

    await tester.enterText(find.byType(TextField), 'Allowance');
    expect(values.last, 'Allowance');
  });

  testWidgets('shows the error text it is given', (tester) async {
    await pumpInApp(
      tester,
      const AppTextField(label: 'Name', errorText: 'Give this a name.'),
    );

    expect(find.text('Give this a name.'), findsOneWidget);
  });
}
