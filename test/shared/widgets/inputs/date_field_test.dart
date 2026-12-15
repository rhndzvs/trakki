import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/date_field.dart';

import '../widget_harness.dart';

void main() {
  final nov20 = DateTime.utc(2026, 11, 20);

  Future<List<DateTime>> pumpDate(
    WidgetTester tester, {
    DateTime? value,
    DateTime? first,
    DateTime? last,
  }) async {
    final picked = <DateTime>[];
    await pumpInApp(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: DateField(
          label: 'Date',
          value: value ?? nov20,
          firstDate: first,
          lastDate: last,
          onChanged: picked.add,
        ),
      ),
    );
    return picked;
  }

  testWidgets('shows the date in the app format with the editable look', (
    tester,
  ) async {
    await pumpDate(tester);

    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Nov 20, 2026'), findsOneWidget);
    expect(find.byIcon(AppIcons.pencilSimple), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(TextField)));
    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(
      decorator.decoration.fillColor ?? theme.inputDecorationTheme.fillColor,
      AppColors.surfaceInput,
    );
  });

  testWidgets('tapping opens the picker and reports a calendar day', (
    tester,
  ) async {
    final picked = await pumpDate(tester);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(picked, [DateTime.utc(2026, 11, 15)]);
    // It never took focus, so no keyboard opened.
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('the picker stops at the last date', (tester) async {
    await pumpDate(tester, last: nov20, first: DateTime.utc(2026, 11));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    final dialog = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(dialog.lastDate, DateTime(2026, 11, 20));
    expect(dialog.firstDate, DateTime(2026, 11));
  });

  testWidgets('a new value always shows (it is never being typed in)', (
    tester,
  ) async {
    final date = ValueNotifier(nov20);
    addTearDown(date.dispose);
    await pumpInApp(
      tester,
      ValueListenableBuilder<DateTime>(
        valueListenable: date,
        builder: (context, value, _) =>
            DateField(label: 'Date', value: value, onChanged: (_) {}),
      ),
    );

    date.value = DateTime.utc(2026, 11, 2);
    await tester.pump();
    expect(find.text('Nov 2, 2026'), findsOneWidget);
  });
}
