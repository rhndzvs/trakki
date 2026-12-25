import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/shared/widgets/cards/kpi_card.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../widget_harness.dart';

void main() {
  const formatter = MoneyFormatter();

  testWidgets('a small grey label over a large amount', (tester) async {
    await pumpInApp(
      tester,
      const KpiCard(label: 'Spent', value: Money(176000), formatter: formatter),
    );
    final label = tester.widget<Text>(find.text('Spent'));
    expect(label.style, AppTextStyles.bodySmall);
    expect(label.style!.color, AppColors.textSecondary);
    expect(find.text('₱1,760.00'), findsOneWidget);
    final amount = tester.widget<MoneyText>(find.byType(MoneyText));
    expect(amount.style, AppTextStyles.headline);
    expect(amount.color, isNull);
  });

  testWidgets('the amount takes a color', (tester) async {
    await pumpInApp(
      tester,
      const KpiCard(
        label: 'Saved',
        value: Money(100000),
        formatter: formatter,
        valueColor: AppColors.success,
      ),
    );
    expect(
      tester.widget<Text>(find.text('₱1,000.00')).style!.color,
      AppColors.success,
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
