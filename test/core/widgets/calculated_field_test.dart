import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/core/widgets/calculated_field.dart';

void main() {
  testWidgets('shows the value with an auto chip, tinted and not editable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CalculatedField(label: 'Total', value: '80%'),
        ),
      ),
    );
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('auto'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CalculatedField),
            matching: find.byType(Container),
          )
          .first,
    );
    expect((box.decoration! as BoxDecoration).color, AppColors.calculatedTint);
  });
}
