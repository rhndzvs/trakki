import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/feedback/empty_state.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the piggy icon, title, and message', (tester) async {
    await pumpInApp(
      tester,
      const EmptyState(
        title: 'No expenses yet',
        message: 'Tap + to log your first one.',
      ),
    );

    expect(find.byIcon(AppIcons.piggyBank), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);
    expect(find.text('Tap + to log your first one.'), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('shows and calls the action', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      EmptyState(
        message: 'Nothing here.',
        actionLabel: 'Try again',
        onAction: () => taps++,
      ),
    );

    await tester.tap(find.text('Try again'));
    expect(taps, 1);
  });
}
