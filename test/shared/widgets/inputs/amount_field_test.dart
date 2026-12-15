import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/shared/widgets/inputs/amount_field.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the currency prefix and label', (tester) async {
    await pumpInApp(
      tester,
      AmountField(label: 'Daily rate', currencySymbol: '₱', onChanged: (_) {}),
    );

    expect(find.text('Daily rate'), findsOneWidget);
    expect(find.text('₱'), findsOneWidget);
  });

  testWidgets('reports typed text as Money, null when empty', (tester) async {
    final values = <Money?>[];
    await pumpInApp(
      tester,
      AmountField(label: 'Amount', currencySymbol: '₱', onChanged: values.add),
    );

    await tester.enterText(find.byType(TextField), '1,760.50');
    expect(values.last, const Money(176050));

    await tester.enterText(find.byType(TextField), '');
    expect(values.last, isNull);
  });

  testWidgets('refuses letters and a third decimal as they are typed', (
    tester,
  ) async {
    final values = <Money?>[];
    await pumpInApp(
      tester,
      AmountField(label: 'Amount', currencySymbol: '₱', onChanged: values.add),
    );

    await tester.enterText(find.byType(TextField), '12.34');
    await tester.enterText(find.byType(TextField), '12.345');
    await tester.enterText(find.byType(TextField), '12a');

    expect(find.text('12.34'), findsOneWidget);
    expect(values.last, const Money(1234));
  });

  testWidgets('shows the initial amount as plain editable digits', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AmountField(
        label: 'Amount',
        currencySymbol: '₱',
        initialValue: const Money(176000),
        onChanged: (_) {},
      ),
    );

    expect(find.text('1760.00'), findsOneWidget);
  });
}
