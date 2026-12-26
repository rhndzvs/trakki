import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/shared/widgets/display/entry_row.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows its parts, takes taps, and is at least 48 dp tall', (
    tester,
  ) async {
    var taps = 0;
    await pumpInApp(
      tester,
      EntryRow(
        icon: const SizedBox.square(dimension: 32),
        title: 'GCash to BPI',
        caption: 'Transfer',
        amount: const MoneyText(Money(50000)),
        onTap: () => taps++,
      ),
    );
    expect(find.text('GCash to BPI'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
    expect(find.text('₱500.00'), findsOneWidget);
    expect(
      tester.getSize(find.byType(EntryRow)).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byType(EntryRow));
    expect(taps, 1);
  });

  testWidgets('long text and a huge amount fit a small phone at 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpInApp(
      tester,
      EntryRow(
        icon: const SizedBox.square(dimension: 32),
        title: '${'Account ' * 4}to ${'Another ' * 4}',
        titleMaxLines: 2,
        caption: 'Transfer · Nov 3, 2026',
        amount: const MoneyText(Money(123456789012), textAlign: TextAlign.end),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(MoneyText)).width,
      lessThanOrEqualTo(160),
    );
  });
}
