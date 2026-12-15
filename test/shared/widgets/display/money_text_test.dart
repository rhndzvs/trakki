import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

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
}
