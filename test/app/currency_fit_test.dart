import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';
import 'package:trakki/shared/widgets/inputs/amount_field.dart';

import '../features/budget/budget_test_harness.dart';
import '../support/app_fonts.dart';
import '../support/app_test_cleanup.dart';
import '../support/open_settings.dart';

/// The app's smallest text size (DESIGN.md section 3). Six figures never
/// shrink below it.
const double smallestReadable = 12;

/// Amounts with long currency symbols, on every screen that shows money, in
/// the whole app with the real font.
void main() {
  late BudgetHarness h;

  setUpAll(loadAppFonts);
  setUp(() => h = BudgetHarness());

  /// Six-figure income and spending, below zero, in [currency].
  Future<void> launch(
    WidgetTester tester,
    Currency currency, {
    required double width,
    required double textScale,
  }) async {
    // Tall, so every list is built without scrolling. One pixel per dp keeps
    // it under the largest picture the renderer can draw.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 6000);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await h.onboard(
      tester,
      income: const IncomeDraft(
        name: 'Salary',
        payModel: PayModel.fixed,
        amount: Money(12345678),
      ),
    );
    await h.run(
      tester,
      () => h.data
          .read(settingsRepositoryProvider)
          .update(currencyCode: currency.code),
    );
    for (final (name, minor) in [('Wants', 23456789), ('Savings', 10000000)]) {
      final id = await h.categoryId(tester, name);
      await h.run(
        tester,
        () => h.data
            .read(transactionRepositoryProvider)
            .add(
              type: TransactionType.expense,
              amount: Money(minor),
              occurredOn: DateTime.utc(2026, 11, 10),
              categoryId: id,
            ),
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(budgetClock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  /// Checks that every amount on screen is whole and inside its space, and
  /// returns the smallest one: its drawn font size, and what it is.
  (double, String) smallestAmount(WidgetTester tester, String screen) {
    expect(tester.takeException(), isNull, reason: screen);
    final amounts = find.byType(MoneyText);
    expect(amounts, findsWidgets, reason: screen);
    var smallest = (double.infinity, '');
    for (var i = 0; i < amounts.evaluate().length; i++) {
      final amount = amounts.at(i);
      final money = tester.widget<MoneyText>(amount);
      final text = find.descendant(of: amount, matching: find.byType(RichText));
      final label = tester.widget<RichText>(text).text.toPlainText();
      final box = tester.getRect(amount);
      final drawn = tester.getRect(text);
      final reason = '$label on $screen';
      expect(label, isNot(contains('…')), reason: reason);
      expect(drawn.left, greaterThanOrEqualTo(box.left - 0.01), reason: reason);
      expect(drawn.right, lessThanOrEqualTo(box.right + 0.01), reason: reason);
      expect(
        box.right,
        lessThanOrEqualTo(
          tester.view.physicalSize.width / tester.view.devicePixelRatio,
        ),
        reason: reason,
      );
      final fontSize = (money.style ?? AppTextStyles.bodyStrong).fontSize!;
      final scaler = MediaQuery.textScalerOf(tester.element(amount));
      final size =
          scaler.scale(fontSize) * drawn.width / tester.getSize(text).width;
      if (size < smallest.$1) {
        smallest = (size, '$reason, normally $fontSize');
      }
    }
    return smallest;
  }

  for (final (width, textScale) in [(320.0, 1.0), (360.0, 1.0), (320.0, 2.0)]) {
    for (final currency in [Currencies.php, Currencies.nzd, Currencies.qar]) {
      testWidgets('${currency.code} six figures, $width dp, ${textScale}x '
          'text: every amount is whole', (tester) async {
        await launch(tester, currency, width: width, textScale: textScale);
        final sizes = [smallestAmount(tester, 'Home')];
        await goTo(tester, 'Insights');
        sizes.add(smallestAmount(tester, 'Insights'));
        await h.tapText(tester, 'All time');
        sizes.add(smallestAmount(tester, 'Insights, all time'));
        await goTo(tester, 'Budget');
        sizes.add(smallestAmount(tester, 'Budget'));
        await goTo(tester, 'Activity');
        sizes.add(smallestAmount(tester, 'Activity'));
        await openSettings(tester);
        await h.tapText(tester, 'Income sources');
        sizes.add(smallestAmount(tester, 'Income sources'));

        final smallest = sizes.reduce((a, b) => a.$1 <= b.$1 ? a : b);
        expect(
          smallest.$1,
          greaterThanOrEqualTo(smallestReadable),
          reason: smallest.$2,
        );
      });
    }

    testWidgets('inputs, $width dp, ${textScale}x text: six figures are whole '
        'beside every symbol, and the field keeps its height', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 700);
      addTearDown(tester.view.reset);
      var smallest = (double.infinity, '');
      for (final currency in Currencies.all) {
        for (final large in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 700),
                  textScaler: TextScaler.linear(textScale),
                ),
                child: Scaffold(
                  body: Padding(
                    // The narrowest it gets: inside a card on a screen.
                    padding: const EdgeInsets.all(
                      AppSpacing.screenPadding + AppSpacing.cardPadding,
                    ),
                    child: AmountField(
                      key: ValueKey((currency.code, large)),
                      label: 'Amount',
                      currencySymbol: currency.symbol,
                      value: const Money(100),
                      large: large,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
          final reason = '${currency.code}, large: $large';
          final height = tester.getSize(find.byType(TextField)).height;
          // Typed one after another into the same focused field.
          await tester.enterText(find.byType(TextField), '123456.78');
          await tester.pump();
          expect(tester.takeException(), isNull, reason: reason);
          expect(
            tester.getSize(find.byType(TextField)).height,
            moreOrLessEquals(height, epsilon: 2),
            reason: reason,
          );
          final editable = tester
              .state<EditableTextState>(find.byType(EditableText))
              .renderEditable;
          expect(
            editable.maxScrollExtent,
            moreOrLessEquals(0, epsilon: 0.01),
            reason: '$reason: part of the amount is out of view',
          );
          final size = editable.textScaler.scale(
            editable.text!.style!.fontSize!,
          );
          if (size < smallest.$1) {
            smallest = (size, reason);
          }
        }
      }
      expect(
        smallest.$1,
        greaterThanOrEqualTo(smallestReadable),
        reason: smallest.$2,
      );
    });
  }
}
