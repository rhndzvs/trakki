import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/account_fields.dart';

import '../widget_harness.dart';

void main() {
  late List<Object?> reported;

  setUp(() => reported = []);

  Future<void> pump(WidgetTester tester, {Money? amount, String? note}) =>
      pumpInApp(
        tester,
        SingleChildScrollView(
          child: AccountFields(
            name: 'GCash',
            amount: amount,
            iconKey: 'wallet',
            formatter: const MoneyFormatter(),
            amountNote: note,
            onNameChanged: reported.add,
            onAmountChanged: reported.add,
            onIconChanged: reported.add,
          ),
        ),
      );

  testWidgets('starts from the values and reports every change', (
    tester,
  ) async {
    await pump(tester, amount: const Money(120000), note: 'A note');
    expect(find.text('GCash'), findsOneWidget);
    expect(find.text('1,200.00'), findsOneWidget);
    expect(find.text('A note'), findsOneWidget);
    expect(find.text('Amount now'), findsNothing);

    await tester.enterText(find.byType(TextField).at(0), 'Maya');
    await tester.enterText(find.byType(TextField).at(1), '5');
    await tester.tap(find.byIcon(AppIcons.bank));
    expect(reported, ['Maya', const Money(500), 'bank']);
  });

  testWidgets('shows what is wrong, by the account rules', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField).at(0), ' ');
    await tester.enterText(find.byType(TextField).at(1), '1');
    await tester.enterText(find.byType(TextField).at(1), '');
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter an amount of 0 or more.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'x' * 31);
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.pumpAndSettle();
    expect(
      find.text('Keep the name to 30 characters or fewer.'),
      findsOneWidget,
    );
    expect(find.text('Enter an amount of 0 or more.'), findsNothing);
  });

  testWidgets('an amount below zero is shown above an empty field', (
    tester,
  ) async {
    await pump(tester, amount: const Money(-5000));
    expect(find.text('Amount now'), findsOneWidget);
    expect(find.text('-₱50.00'), findsOneWidget);
    expect(find.text('New amount'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      isEmpty,
    );
  });
}
