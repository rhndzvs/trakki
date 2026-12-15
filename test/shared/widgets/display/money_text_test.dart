import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../widget_harness.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows formatted money', (tester) async {
    await tester.pumpWidget(_wrap(const MoneyText(Money(176000))));

    expect(find.text('₱1,760.00'), findsOneWidget);
  });

  testWidgets('uses the given style token with tabular figures', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const MoneyText(Money(-32000), style: AppTextStyles.headline)),
    );

    final text = tester.widget<Text>(find.text('-₱320.00'));
    expect(text.style?.fontSize, AppTextStyles.headline.fontSize);
    expect(text.style?.fontFeatures, isNotEmpty);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('applies a color override and custom formatter', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const MoneyText(
          Money(500),
          color: AppColors.danger,
          formatter: MoneyFormatter(symbol: r'$'),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text(r'$5.00'));
    expect(text.style?.color, AppColors.danger);
  });

  testWidgets('signed shows + for positive and - for negative', (tester) async {
    await pumpInApp(
      tester,
      const Column(
        children: [
          MoneyText(Money(100000), signed: true),
          MoneyText(Money(-25000), signed: true),
        ],
      ),
    );
    expect(find.text('+₱1,000.00'), findsOneWidget);
    expect(find.text('-₱250.00'), findsOneWidget);
  });
}
