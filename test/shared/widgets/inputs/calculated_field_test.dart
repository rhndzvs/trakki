import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/calculated_field.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows label, formatted value, and a calculator icon', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const CalculatedField(label: 'Income this period', value: Money(1400000)),
    );

    expect(find.text('Income this period'), findsOneWidget);
    expect(find.text('₱14,000.00'), findsOneWidget);
    expect(find.byIcon(AppIcons.calculator), findsOneWidget);
    expect(find.byIcon(AppIcons.pencilSimple), findsNothing);
  });

  testWidgets('looks calculated: Level 2 fill and secondary text', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const CalculatedField(label: 'Income', value: Money(100)),
    );

    final box = tester.widget<Container>(
      find
          .ancestor(of: find.text('₱1.00'), matching: find.byType(Container))
          .first,
    );
    expect((box.decoration! as BoxDecoration).color, AppColors.surface2);
    final text = tester.widget<Text>(find.text('₱1.00'));
    expect(text.style?.color, AppColors.textSecondary);
  });

  testWidgets('is not focusable or editable', (tester) async {
    await pumpInApp(
      tester,
      const CalculatedField(label: 'Income', value: Money(100)),
    );

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    expect(
      tester.getSemantics(find.byType(CalculatedField)),
      isSemantics(label: 'Income', value: '₱1.00', isReadOnly: true),
    );
  });

  testWidgets('text: shows a read-only value that is not money', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const CalculatedField.text(label: 'Kind', text: 'Per-unit cost'),
    );
    expect(find.text('Per-unit cost'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    expect(
      tester.getSemantics(find.byType(CalculatedField)),
      isSemantics(label: 'Kind', value: 'Per-unit cost', isReadOnly: true),
    );
  });
}
