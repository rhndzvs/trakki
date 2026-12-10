import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  const slide1 = 'Plan your internship allowance';
  const slide2 = 'How the budget split works';
  const slide3 = 'Your data stays on your phone';

  Future<bool> introSeen(WidgetTester tester) async => (await tester.runAsync(
    () => AppStateRepository(db).watchIntroSeen().first,
  ))!;

  testWidgets('first launch shows three slides with dots and Next', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, db);

    expect(find.text(slide1), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 1 of 3'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tapText(tester, 'Next');
    expect(find.text(slide2), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 2 of 3'), findsOneWidget);
    // The split slide names every category, Commute first.
    for (final c in BudgetCategory.values) {
      expect(find.text(c.label), findsOneWidget);
    }

    await tapText(tester, 'Next');
    expect(find.text(slide3), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    // Skip makes no sense on the last slide: it is hidden, not read out, and
    // does nothing if its empty space is tapped.
    expect(find.semantics.byLabel('Skip'), findsNothing);
    await tester.tap(find.text('Skip'), warnIfMissed: false);
    await settle(tester);
    expect(find.text(slide3), findsOneWidget);
    semantics.dispose();
    await unmount(tester);
  });

  testWidgets('swiping moves between slides', (tester) async {
    await pumpApp(tester, db);
    await tester.drag(find.text(slide1), const Offset(-400, 0));
    await settle(tester);
    expect(find.text(slide2), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('system back steps back through the slides', (tester) async {
    await pumpApp(tester, db);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    expect(find.text(slide3), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(slide2), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Get started saves that the intro was seen and opens setup', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Get started');

    expect(find.text('When is your internship?'), findsOneWidget);
    expect(await introSeen(tester), isTrue);
    await unmount(tester);
  });

  testWidgets('Skip opens setup, and the intro stays skipped next launch', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await skipIntro(tester);
    expect(find.text('When is your internship?'), findsOneWidget);
    expect(await introSeen(tester), isTrue);

    // Close the app before finishing setup, then open it again.
    await unmount(tester);
    await pumpApp(tester, db);
    expect(find.text(slide1), findsNothing);
    expect(find.text('When is your internship?'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('existing users with data skip onboarding', (tester) async {
    // Data saved before onboarding existed: the intro flag was never set.
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db);
    expect(find.text(slide1), findsNothing);
    expect(find.text('When is your internship?'), findsNothing);
    expect(find.text('Total Internship Allowance'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Replay intro in Settings shows the slides and returns', (
    tester,
  ) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db);
    await openSettings(tester);

    await tapText(tester, 'Replay intro');
    expect(find.text(slide1), findsOneWidget);
    await tapText(tester, 'Skip');
    expect(find.text('Replay intro'), findsOneWidget); // back on Settings

    // Going all the way through ends with Done instead of Get started.
    await tapText(tester, 'Replay intro');
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    expect(find.text('Get started'), findsNothing);
    await tapText(tester, 'Done');
    expect(find.text('Replay intro'), findsOneWidget); // back on Settings
    await unmount(tester);
  });

  testWidgets('with reduce motion on, slides change without animating', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, db);

    await tester.tap(find.text('Next'));
    // One frame, no settling: the next slide is already fully in place and
    // the old one is gone. (The button's own ink ripple may still run.)
    await tester.pump();
    expect(tester.getTopLeft(find.text(slide2)).dx, greaterThanOrEqualTo(0));
    expect(find.text(slide1), findsNothing);
    await unmount(tester);
  });
}
