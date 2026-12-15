import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/feedback/empty_state.dart';
import 'package:trakki/shared/widgets/navigation/app_scaffold.dart';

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

  group('room for the Add button', () {
    double bottomPadding(WidgetTester tester) =>
        (tester
                    .widget<SingleChildScrollView>(
                      find.descendant(
                        of: find.byType(EmptyState),
                        matching: find.byType(SingleChildScrollView),
                      ),
                    )
                    .padding!
                as EdgeInsets)
            .bottom;

    Future<void> pumpScreen(WidgetTester tester, Widget body) =>
        tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: AppScaffold(
              padding: EdgeInsets.zero,
              floatingActionButton: FloatingActionButton(
                onPressed: () {},
                child: const SizedBox(),
              ),
              body: AppScaffold(body: body),
            ),
          ),
        );

    testWidgets('as a whole screen, keeps its message clear of the button', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 1200); // 320 × 400 dp
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpScreen(
        tester,
        const EmptyState(
          title: 'No transactions yet',
          message: 'Everything you log will show up here, grouped by day.',
        ),
      );

      expect(
        bottomPadding(tester),
        AppSpacing.xl + AppSpacing.addButtonClearance,
      );
      // Scrolled to the end, the message sits above the button.
      await tester.drag(find.byType(EmptyState), const Offset(0, -1000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.textContaining('Everything you log')).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(FloatingActionButton)).top,
        ),
      );
    });

    testWidgets('inside a list adds nothing; the list leaves the room', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        ListView(children: const [EmptyState(message: 'No categories yet.')]),
      );
      expect(bottomPadding(tester), AppSpacing.xl);
    });

    testWidgets('without the Add button adds nothing', (tester) async {
      await pumpInApp(tester, const EmptyState(message: 'Nothing here.'));
      expect(bottomPadding(tester), AppSpacing.xl);
    });
  });
}
