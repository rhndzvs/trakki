import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/test_database.dart';

/// How setup moves between steps: the back arrow, the slide, the progress
/// bar, and the layout around the fields and the Next button.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> openSetup(WidgetTester tester) async {
    await tester.runAsync(() => AppStateRepository(db).setIntroSeen());
    await pumpApp(tester, db);
    expect(find.text('When is your internship?'), findsOneWidget);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  double progress(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value!;
  double left(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dx;

  const dates = 'When is your internship?';
  const rate = "What's your daily rate?";

  testWidgets('the back arrow is a 48 px target labelled Back', (tester) async {
    await openSetup(tester);
    final arrow = find.byTooltip('Back');
    expect(tester.getSize(arrow).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(arrow).height, greaterThanOrEqualTo(48));
    // Screen readers announce it as a "Back" button.
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(arrow),
      isSemantics(tooltip: 'Back', isButton: true),
    );
    semantics.dispose();
    // It shares a row with the progress bar.
    expect(
      tester.getCenter(arrow).dy,
      closeTo(tester.getCenter(find.text('Step 1 of 5')).dy, 24),
    );
    await unmount(tester);
  });

  testWidgets('back from the first step reopens the intro, then returns', (
    tester,
  ) async {
    await openSetup(tester);
    await tapText(tester, 'Next');
    await tester.enterText(field('Daily rate (optional)'), '650');
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('Plan your internship allowance'), findsOneWidget);

    await tapText(tester, 'Skip');
    expect(find.text('Step 1 of 5'), findsOneWidget);
    await tapText(tester, 'Next');
    expect(find.text('650'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('steps slide forward from the right and back from the left', (
    tester,
  ) async {
    await openSetup(tester);
    final restX = left(tester, dates);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(left(tester, rate), greaterThan(restX));
    expect(left(tester, dates), lessThan(restX));
    // The bar is part way between 1/5 and 2/5.
    expect(progress(tester), inExclusiveRange(0.2, 0.4));
    await settle(tester);
    expect(left(tester, rate), restX);
    expect(progress(tester), closeTo(0.4, 0.001));

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(left(tester, dates), lessThan(restX));
    expect(left(tester, rate), greaterThan(restX));
    await settle(tester);
    await unmount(tester);
  });

  testWidgets('with reduce motion on, steps and the bar change at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openSetup(tester);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump();
    expect(find.text(dates), findsNothing);
    expect(find.text(rate), findsOneWidget);
    expect(progress(tester), closeTo(0.4, 0.001));
    await settle(tester);
    await unmount(tester);
  });

  testWidgets('fields stand alone, without a card around them', (tester) async {
    await openSetup(tester);
    for (var i = 0; i < 4; i++) {
      expect(find.byType(Card), findsNothing, reason: 'step ${i + 1}');
      await tapText(tester, 'Next');
    }
    // The review is a list of answers, so it keeps its one card.
    expect(find.byType(Card), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the daily rate is large and focused, so the keyboard opens', (
    tester,
  ) async {
    await openSetup(tester);
    await tapText(tester, 'Next');
    final input = tester.widget<EditableText>(
      find.descendant(
        of: field('Daily rate (optional)'),
        matching: find.byType(EditableText),
      ),
    );
    expect(input.focusNode.hasFocus, isTrue);
    expect(input.style.fontSize, 32);
    expect(input.keyboardType.decimal, isTrue);
    expect(find.text('₱ '), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Next stays above the keyboard on every step', (tester) async {
    await openSetup(tester);
    const keyboard = 320.0;
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboard * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await settle(tester);
    final screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;

    for (var i = 0; i < 5; i++) {
      final label = i == 4 ? 'Start planning' : 'Next';
      final button = find.widgetWithText(FilledButton, label);
      expect(
        tester.getBottomLeft(button).dy,
        lessThanOrEqualTo(screen - keyboard),
        reason: 'step ${i + 1}',
      );
      if (i < 4) {
        await tester.tap(button);
        await settle(tester);
      }
    }
    await unmount(tester);
  });
}
