import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/validators/income_validator.dart';
import 'package:trakki/shared/widgets/inputs/payday_fields.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('reports the days in order, and null while they are not valid', (
    tester,
  ) async {
    final reported = <Paydays?>[];
    await pumpInApp(
      tester,
      SingleChildScrollView(
        child: PaydayFields(initial: Paydays.none, onChanged: reported.add),
      ),
    );
    expect(find.text(PaydayFields.noDateHelper), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text(PaydayFields.once));
    await tester.pump();
    expect(reported.last, const Paydays.once(15));

    await tester.tap(find.text(PaydayFields.twice));
    await tester.pump();
    expect(reported.last, const Paydays.twice(15, 30));

    // 28 and 30 could be the same day in February.
    await tester.enterText(find.byType(TextField).at(0), '28');
    await tester.pump();
    expect(reported.last, isNull);
    expect(
      find.text(PaydayFields.messageFor(IncomeValidationError.paydaysTooClose)),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).at(1), '5');
    await tester.pump();
    expect(reported.last, const Paydays.twice(5, 28));

    await tester.tap(find.text(PaydayFields.noDate));
    await tester.pump();
    expect(reported.last, Paydays.none);
  });

  test('what the amount means', () {
    String label(PayModel model, Paydays days) =>
        PaydayFields.amountLabel(model, days);
    expect(label(PayModel.fixed, Paydays.none), 'Amount each month');
    expect(label(PayModel.fixed, const Paydays.once(5)), 'Amount each month');
    expect(
      label(PayModel.fixed, const Paydays.twice(5, 20)),
      'Amount each payday',
    );
    expect(label(PayModel.perDay, const Paydays.twice(5, 20)), 'Daily rate');
  });
}
