import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/section_header.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the title without an action by default', (tester) async {
    await pumpInApp(tester, const SectionHeader(title: 'Categories'));

    expect(find.text('Categories'), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('shows and calls the action', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      SectionHeader(
        title: 'Categories',
        actionLabel: 'Edit',
        onAction: () => taps++,
      ),
    );

    await tester.tap(find.text('Edit'));
    expect(taps, 1);
  });

  testWidgets('a very long title does not overflow', (tester) async {
    await pumpInApp(
      tester,
      SectionHeader(
        title: 'A really long section title ' * 10,
        actionLabel: 'Edit',
        onAction: () {},
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
