import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/navigation/month_switcher.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the period dates and reports taps', (tester) async {
    var previous = 0;
    var next = 0;
    await pumpInApp(
      tester,
      MonthSwitcher(
        start: DateTime.utc(2026, 12, 3),
        end: DateTime.utc(2027, 1, 2),
        onPrevious: () => previous++,
        onNext: () => next++,
      ),
    );

    expect(find.text('Dec 3 - Jan 2, 2027'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous period'));
    await tester.tap(find.byTooltip('Next period'));
    expect(previous, 1);
    expect(next, 1);
  });

  testWidgets('a null callback disables that arrow', (tester) async {
    await pumpInApp(
      tester,
      MonthSwitcher(
        start: DateTime.utc(2026, 11, 3),
        end: DateTime.utc(2026, 12, 2),
        onPrevious: null,
        onNext: () {},
      ),
    );

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
    expect(buttons.first.onPressed, isNull);
    expect(buttons.last.onPressed, isNotNull);
  });

  testWidgets('arrows are 48 dp targets', (tester) async {
    await pumpInApp(
      tester,
      MonthSwitcher(
        start: DateTime.utc(2026, 11, 3),
        end: DateTime.utc(2026, 12, 2),
        onPrevious: () {},
        onNext: () {},
      ),
    );

    for (final element in find.byType(IconButton).evaluate()) {
      final size = tester.getSize(find.byWidget(element.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });
}
