import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../widget_harness.dart';

void main() {
  const formatter = MoneyFormatter();

  testWidgets('shows the label, the amount, and the caption', (tester) async {
    await pumpInApp(
      tester,
      const KpiCard(
        label: 'Total spent',
        value: Money(176000),
        formatter: formatter,
        caption: 'Archived',
        leading: Icon(Icons.star),
      ),
    );
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('₱1,760.00'), findsOneWidget);
    expect(find.text('Archived'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(
      tester.widget<MoneyText>(find.byType(MoneyText)).style,
      AppTextStyles.title,
    );
  });

  testWidgets('the hero card uses the display style', (tester) async {
    await pumpInApp(
      tester,
      const KpiCard.hero(
        label: 'Total income',
        value: Money(1400000),
        formatter: formatter,
      ),
    );
    expect(find.text('₱14,000.00'), findsOneWidget);
    expect(
      tester.widget<MoneyText>(find.byType(MoneyText)).style,
      AppTextStyles.display,
    );
  });

  testWidgets('a long label and a huge amount fit a narrow card at 2x text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 160,
                child: KpiCard(
                  label: 'A very long category name that goes on and on and on',
                  value: Money(99999999999),
                  formatter: formatter,
                  caption: 'Archived',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
