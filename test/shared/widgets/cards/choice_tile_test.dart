import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/shared/widgets/cards/choice_tile.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows title and description, and calls onTap', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      ChoiceTile(
        title: 'Per day',
        description: 'A daily rate times the days you work.',
        selected: false,
        onTap: () => taps++,
      ),
    );

    expect(find.text('Per day'), findsOneWidget);
    expect(find.text('A daily rate times the days you work.'), findsOneWidget);
    await tester.tap(find.text('Per day'));
    expect(taps, 1);
  });

  testWidgets('selected shows a check icon and is announced as selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      ChoiceTile(title: 'Fixed', selected: true, onTap: () {}),
    );

    expect(find.byIcon(AppIcons.checkCircleFill), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ChoiceTile)),
      isSemantics(label: 'Fixed', isSelected: true, isButton: true),
    );
    handle.dispose();
  });

  testWidgets('unselected shows an empty circle and is not selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      ChoiceTile(title: 'Fixed', selected: false, onTap: () {}),
    );

    expect(find.byIcon(AppIcons.circle), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ChoiceTile)),
      isSemantics(label: 'Fixed', isSelected: false),
    );
    handle.dispose();
  });
}
