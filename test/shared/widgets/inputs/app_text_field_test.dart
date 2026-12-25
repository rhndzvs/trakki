import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/app_text_field.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows a visible label, the initial text, and a pencil', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const AppTextField(label: 'Name', value: 'Internship'),
    );

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Internship'), findsOneWidget);
    expect(find.byIcon(AppIcons.pencilSimple), findsOneWidget);
  });

  testWidgets('uses the white input fill (editable look)', (tester) async {
    await pumpInApp(tester, const AppTextField(label: 'Name'));

    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    final theme = Theme.of(tester.element(find.byType(InputDecorator)));
    final fill =
        decorator.decoration.fillColor ?? theme.inputDecorationTheme.fillColor;
    expect(fill, AppColors.surfaceInput);
  });

  for (final large in [false, true]) {
    testWidgets('the input is at least 48 dp tall, large: $large', (
      tester,
    ) async {
      await pumpInApp(
        tester,
        AppTextField(label: 'Amount', value: '700.00', large: large),
      );
      expect(
        tester.getSize(find.byType(TextField)).height,
        greaterThanOrEqualTo(AppSpacing.minTouchTarget),
      );
    });
  }

  testWidgets('reports typed text', (tester) async {
    final values = <String>[];
    await pumpInApp(tester, AppTextField(label: 'Name', onChanged: values.add));

    await tester.enterText(find.byType(TextField), 'Allowance');
    expect(values.last, 'Allowance');
  });

  testWidgets('shows the error text it is given', (tester) async {
    await pumpInApp(
      tester,
      const AppTextField(label: 'Name', errorText: 'Give this a name.'),
    );

    expect(find.text('Give this a name.'), findsOneWidget);
  });

  group('syncing from data', () {
    /// Hosts the field with a [value] the test can change, like a stream.
    Future<ValueNotifier<String>> pumpSynced(WidgetTester tester) async {
      final data = ValueNotifier('20');
      addTearDown(data.dispose);
      await pumpInApp(
        tester,
        ValueListenableBuilder<String>(
          valueListenable: data,
          builder: (context, value, _) =>
              AppTextField(label: 'Workdays', value: value),
        ),
      );
      return data;
    }

    TextEditingValue editing(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).controller!.value;

    testWidgets('takes the new value while not focused', (tester) async {
      final data = await pumpSynced(tester);

      data.value = '22';
      await tester.pump();

      expect(editing(tester).text, '22');
      expect(
        editing(tester).selection,
        const TextSelection.collapsed(offset: 2),
      );
    });

    testWidgets('a read-only field takes the new value even with focus', (
      tester,
    ) async {
      final data = ValueNotifier('old');
      addTearDown(data.dispose);
      await pumpInApp(
        tester,
        ValueListenableBuilder<String>(
          valueListenable: data,
          builder: (context, value, _) =>
              AppTextField(label: 'Date', value: value, readOnly: true),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode!.hasFocus, isTrue, reason: 'a tap focuses it');

      data.value = 'new';
      await tester.pump();
      expect(find.text('new'), findsOneWidget);
    });

    testWidgets('never overwrites text or cursor while the user types', (
      tester,
    ) async {
      final data = await pumpSynced(tester);
      await tester.enterText(find.byType(TextField), '215');
      final controller = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      controller.selection = const TextSelection.collapsed(offset: 1);
      await tester.pump();

      data.value = '7';
      await tester.pump();

      expect(editing(tester).text, '215');
      expect(
        editing(tester).selection,
        const TextSelection.collapsed(offset: 1),
      );
    });
  });

  group('losing focus', () {
    bool focused(WidgetTester tester, [int index = 0]) => tester
        .widget<TextField>(find.byType(TextField).at(index))
        .focusNode!
        .hasFocus;

    Future<void> open(WidgetTester tester) async {
      addTearDown(tester.view.reset);
      await pumpInApp(
        tester,
        ListView(
          children: const [
            AppTextField(label: 'First'),
            AppTextField(label: 'Second'),
            Text('Outside'),
            SizedBox(height: 2000),
          ],
        ),
      );
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      expect(focused(tester), isTrue);
    }

    void keyboard(WidgetTester tester, double height) =>
        tester.view.viewInsets = FakeViewPadding(bottom: height);

    testWidgets('when the keyboard has closed, not while it moves', (
      tester,
    ) async {
      await open(tester);
      for (final height in [100.0, 300.0, 200.0, 1.0]) {
        keyboard(tester, height);
        await tester.pump();
        expect(focused(tester), isTrue, reason: '$height');
      }
      keyboard(tester, 0);
      await tester.pump();
      expect(focused(tester), isFalse);

      // It can be used again.
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      expect(focused(tester), isTrue);
    });

    testWidgets('a tap outside, but not a drag', (tester) async {
      await open(tester);
      await tester.drag(find.text('Outside'), const Offset(0, -40));
      await tester.pump();
      expect(focused(tester), isTrue);

      await tester.tap(find.text('Outside'));
      await tester.pump();
      expect(focused(tester), isFalse);
    });

    testWidgets('a tap on another field moves the focus there', (tester) async {
      await open(tester);
      await tester.tap(find.byType(TextField).at(1));
      await tester.pump();
      expect(focused(tester), isFalse);
      expect(focused(tester, 1), isTrue);
    });
  });

  testWidgets('validator errors show only after an edit and follow the text', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AppTextField(
        label: 'Name',
        validator: (text) => text.isEmpty ? 'Give this a name.' : null,
      ),
    );
    expect(find.text('Give this a name.'), findsNothing);

    await tester.enterText(find.byType(TextField), 'A');
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('Give this a name.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Allowance');
    await tester.pump();
    expect(find.text('Give this a name.'), findsNothing);
  });
}
