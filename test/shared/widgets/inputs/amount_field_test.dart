import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/shared/widgets/inputs/amount_field.dart';

import '../widget_harness.dart';

TextEditingValue _value(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.value;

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

  group('while typing', () {
    /// Types [text] one key at a time at the cursor.
    Future<void> press(WidgetTester tester, String text) async {
      for (final key in text.split('')) {
        final now = _value(tester);
        final at = now.selection.extentOffset;
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: now.text.replaceRange(at, at, key),
            selection: TextSelection.collapsed(offset: at + 1),
          ),
        );
        await tester.pump();
      }
    }

    /// Deletes the character before the cursor, or after it.
    Future<void> erase(WidgetTester tester, {bool forward = false}) async {
      final now = _value(tester);
      final at = now.selection.extentOffset - (forward ? 0 : 1);
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: now.text.replaceRange(at, at + 1, ''),
          selection: TextSelection.collapsed(offset: at),
        ),
      );
      await tester.pump();
    }

    Future<List<Money?>> open(WidgetTester tester, [String text = '']) async {
      final values = <Money?>[];
      await pumpInApp(
        tester,
        AmountField(
          label: 'Amount',
          currencySymbol: '₱',
          onChanged: values.add,
        ),
      );
      await tester.showKeyboard(find.byType(TextField));
      await press(tester, text);
      return values;
    }

    /// The text with `|` at the cursor.
    String shown(WidgetTester tester) {
      final now = _value(tester);
      final at = now.selection.extentOffset;
      return now.text.replaceRange(at, at, '|');
    }

    void moveTo(WidgetTester tester, int offset) =>
        tester.widget<TextField>(find.byType(TextField)).controller!.selection =
            TextSelection.collapsed(offset: offset);

    testWidgets('commas come and the cursor stays at the end', (tester) async {
      final values = await open(tester);
      for (final (key, text) in [
        ('1', '1|'),
        ('2', '12|'),
        ('3', '123|'),
        ('4', '1,234|'),
        ('5', '12,345|'),
        ('6', '123,456|'),
        ('7', '1,234,567|'),
        ('.', '1,234,567.|'),
        ('8', '1,234,567.8|'),
        ('9', '1,234,567.89|'),
        ('1', '1,234,567.89|'),
      ]) {
        await press(tester, key);
        expect(shown(tester), text);
      }
      expect(values.last, const Money(123456789));
      expect(values[4], const Money(1234500));
    });

    testWidgets('typing and erasing in the middle keep the place', (
      tester,
    ) async {
      final values = await open(tester, '1234.50');
      moveTo(tester, 3);
      await press(tester, '9');
      expect(shown(tester), '12,9|34.50');
      await erase(tester);
      expect(shown(tester), '1,2|34.50');

      // Taking the first digit out leaves the rest for a new one.
      moveTo(tester, 1);
      await erase(tester);
      expect(shown(tester), '|234.50');
      await press(tester, '7');
      expect(shown(tester), '7,|234.50');
      expect(values.last, const Money(723450));
    });

    testWidgets('erasing a comma erases the digit beside it', (tester) async {
      await open(tester, '12345');
      moveTo(tester, 3);
      await erase(tester);
      expect(shown(tester), '1,|345');

      moveTo(tester, 1);
      await erase(tester, forward: true);
      expect(shown(tester), '1|45');
    });

    testWidgets('a dot first means zero', (tester) async {
      final values = await open(tester, '.5');
      expect(shown(tester), '0.5|');
      expect(values.last, const Money(50));
    });

    for (final (typed, left) in [
      ('12345', '12,345.00'),
      ('12345.', '12,345.00'),
      ('12345.6', '12,345.60'),
      ('12345.67', '12,345.67'),
      ('0', '0.00'),
      ('', ''),
      // The largest amount, then one digit too many.
      ('999999999999.99', '999,999,999,999.99'),
      ('1234567890123', '1,234,567,890,123'),
    ]) {
      testWidgets('"$typed" becomes "$left" when the field is left', (
        tester,
      ) async {
        final values = await open(tester, typed);
        final reported = [...values];
        FocusManager.instance.primaryFocus!.unfocus();
        await tester.pump();
        expect(_value(tester).text, left);
        expect(values, reported, reason: 'the amount did not change');
      });
    }
  });

  testWidgets('the symbol shows while empty, focused or not', (tester) async {
    await pumpInApp(
      tester,
      AmountField(label: 'Amount', currencySymbol: '₱', onChanged: (_) {}),
    );
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.text('₱'),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;
    expect(opacity(), 1);
    await tester.showKeyboard(find.byType(TextField));
    await tester.pump();
    expect(opacity(), 1);
    // The placeholder starts where the text will, right after the symbol.
    expect(
      tester.getRect(find.text('0.00')).left,
      greaterThanOrEqualTo(tester.getRect(find.text('₱')).right),
    );
  });

  testWidgets('shows the initial amount with commas and two decimals', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AmountField(
        label: 'Amount',
        currencySymbol: '₱',
        value: const Money(176000),
        onChanged: (_) {},
      ),
    );

    expect(find.text('1,760.00'), findsOneWidget);
  });

  testWidgets('validator sees the parsed amount after the user edits', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AmountField(
        label: 'Amount',
        currencySymbol: '₱',
        value: const Money(70000),
        validator: (amount) => amount == null ? 'Enter an amount.' : null,
        onChanged: (_) {},
      ),
    );
    expect(find.text('Enter an amount.'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('Enter an amount.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '650');
    await tester.pump();
    expect(find.text('Enter an amount.'), findsNothing);
  });

  testWidgets('large uses the headline style', (tester) async {
    await pumpInApp(
      tester,
      AmountField(
        label: 'Amount',
        currencySymbol: '₱',
        large: true,
        onChanged: (_) {},
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style, AppTextStyles.headline);
  });
}
