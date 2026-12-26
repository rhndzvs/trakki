import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_demo_frame.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide_peek.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide_pose.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_setup_fade.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';

import '../../data/test_harness.dart';
import '../../support/app_test_cleanup.dart';

// Midday UTC, so the phone's local day is Nov 20 in any common time zone.
final DateTime _now = DateTime.utc(2026, 11, 20, 12);
DateTime _clock() => _now;

const String _page1 = 'Welcome to Trakki';
const String _page2 = 'Plan every peso';
const String _page3 = 'Track as you go';
const String _nameStep = 'What should we call you?';

void main() {
  late AppDatabase db;

  setUp(() {
    db = openTestDatabase();
    closeDatabaseOnTearDown(db);
  });

  /// A phone screen in dp.
  void useScreen(WidgetTester tester, {Size size = const Size(360, 780)}) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  void textScale(WidgetTester tester, double scale) {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(_clock),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await settleDatabase(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settleDatabase(tester);
  }

  /// The phone's back gesture.
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settleDatabase(tester);
  }

  group('flow (reduce motion)', () {
    testWidgets('Next, Next, Get started opens the name step', (tester) async {
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);

      expect(find.text(_page1), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Get started'), findsNothing);
      // Skip sits on the left of Next, in one row.
      final skip = tester.getCenter(find.text('Skip'));
      final next = tester.getCenter(find.text('Next'));
      expect(skip.dx, lessThan(next.dx));
      expect(skip.dy, moreOrLessEquals(next.dy));

      await tap(tester, 'Next');
      expect(find.text(_page2), findsOneWidget);

      await tap(tester, 'Next');
      expect(find.text(_page3), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('Next'), findsNothing);
      expect(find.text('Get started'), findsOneWidget);

      await tap(tester, 'Get started');
      expect(find.text(_nameStep), findsOneWidget);
    });

    testWidgets('Skip on page 1 opens the name step', (tester) async {
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);

      await tap(tester, 'Skip');
      expect(find.text(_nameStep), findsOneWidget);
    });

    testWidgets('swiping moves between pages', (tester) async {
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await settleDatabase(tester);
      expect(find.text(_page2), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await settleDatabase(tester);
      expect(find.text('Get started'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await settleDatabase(tester);
      expect(find.text(_page2), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('back steps through the tour, and the name step returns to '
        'the page the user left', (tester) async {
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);

      await tap(tester, 'Next');
      await tap(tester, 'Next');
      expect(find.text(_page3), findsOneWidget);

      await systemBack(tester);
      expect(find.text(_page2), findsOneWidget);
      await systemBack(tester);
      expect(find.text(_page1), findsOneWidget);

      // Skip from page 2, then back (system gesture) lands on page 2.
      await tap(tester, 'Next');
      await tap(tester, 'Skip');
      expect(find.text(_nameStep), findsOneWidget);
      await systemBack(tester);
      expect(find.text(_page2), findsOneWidget);

      // The on-screen back button does the same.
      await tap(tester, 'Skip');
      await tester.tap(find.byTooltip('Back'));
      await settleDatabase(tester);
      expect(find.text(_page2), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('the whole path ends in the shell with the data saved', (
      tester,
    ) async {
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);

      await tap(tester, 'Next');
      await tap(tester, 'Next');
      await tap(tester, 'Get started');
      await tap(tester, 'Continue');
      await tap(tester, 'Continue');
      await tap(tester, 'Continue');
      await tester.ensureVisible(find.text('With family'));
      await tap(tester, 'With family');
      await tap(tester, 'Continue');
      await tap(tester, 'Continue');
      await tester.enterText(find.byType(TextField).at(0), 'Internship');
      await tester.enterText(find.byType(TextField).at(1), '700');
      await tap(tester, 'Start tracking');
      await tap(tester, 'Go to Home');

      expect(find.byType(AppShell), findsOneWidget);
      final categories = (await tester.runAsync(
        () => db.select(db.categoriesTable).get(),
      ))!;
      expect(categories.map((c) => c.name), [
        'Needs',
        'Family Support',
        'Wants',
        'Savings',
      ]);
      final source = (await tester.runAsync(
        () => db.select(db.incomeSourcesTable).get(),
      ))!.single;
      expect(source.name, 'Internship');
      expect(source.amountMinor, 70000);
    });
  });

  group('finished frames (reduce motion)', () {
    testWidgets('every page shows exact amounts and nothing animates', (
      tester,
    ) async {
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);
      expect(tester.binding.transientCallbackCount, 0);

      await tap(tester, 'Next');
      expect(tester.binding.transientCallbackCount, 0);
      for (final amount in ['₱14,000.00', '₱7,000.00', '₱2,800.00']) {
        expect(find.text(amount), findsOneWidget, reason: amount);
      }
      // Wants and Savings are both 15%.
      expect(find.text('₱2,100.00'), findsNWidgets(2));
      // Every peso has a category, so there is no line for the rest.
      expect(find.text('Unallocated'), findsNothing);
      expect(find.text('₱0.00'), findsNothing);

      await tap(tester, 'Next');
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.text('On track'), findsOneWidget);
      expect(find.text('₱1,750.00'), findsOneWidget, reason: 'Wants left');
      expect(find.text('₱500.00'), findsOneWidget, reason: 'Savings saved');
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('-₱350.00'), findsOneWidget);
      expect(find.text('+₱500.00'), findsOneWidget);
      expect(find.text('-₱500.00'), findsNothing);
      expect(find.text('Wants · Today'), findsOneWidget);
      expect(find.text('Savings · Today'), findsOneWidget);
    });
  });

  group('playback (motion on)', () {
    TourGuidePose standing(WidgetTester tester) =>
        tester.widget<TourGuide>(find.byType(TourGuide)).pose;

    TourPeekPose peeking(WidgetTester tester) =>
        tester.widgetList<TourGuidePeek>(find.byType(TourGuidePeek)).first.pose;

    void expectNothingRuns(WidgetTester tester, String reason) {
      expect(tester.binding.transientCallbackCount, 0, reason: reason);
      expect(tester.binding.hasScheduledFrame, isFalse, reason: reason);
    }

    /// Taps [text], then lets [ms] pass from the frame after the tap.
    Future<void> tapAndWait(WidgetTester tester, String text, int ms) async {
      await tester.tap(find.text(text));
      await tester.pump();
      await tester.pump(Duration(milliseconds: ms));
    }

    double opacityOver(WidgetTester tester, String text) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text(text),
                matching: find.descendant(
                  of: find.byType(TourSetupFade),
                  matching: find.byType(FadeTransition),
                ),
              )
              .last,
        )
        .opacity
        .value;

    /// Lets [ms] pass in small steps, so the bars, which take 200 ms to
    /// follow each new amount, move as they do on a phone.
    Future<void> play(WidgetTester tester, int ms) async {
      for (var passed = 0; passed < ms; passed += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('each page plays once, then nothing runs and she stands '
        'still', (tester) async {
      useScreen(tester);
      await launch(tester);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 3600));
      expectNothingRuns(tester, 'page 1');
      expect(standing(tester), same(TourGuidePose.welcomeStill));
      expect(find.text('Hi!'), findsOneWidget);

      await tapAndWait(tester, 'Next', 300);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await play(tester, 4800);
      expectNothingRuns(tester, 'page 2');
      expect(peeking(tester), same(TourPeekPose.still));

      await tapAndWait(tester, 'Next', 300);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await play(tester, 4100);
      expectNothingRuns(tester, 'page 3');
      expect(standing(tester), same(TourGuidePose.trackStill));
      expect(find.text('₱500.00'), findsOneWidget);

      // Much later, still the same.
      await tester.pump(const Duration(seconds: 30));
      expectNothingRuns(tester, 'page 3, later');
      expect(standing(tester), same(TourGuidePose.trackStill));
    });

    testWidgets('Get started fades into the name step, and a double tap '
        'cannot skip it', (tester) async {
      useScreen(tester);
      await launch(tester);
      await tapAndWait(tester, 'Next', 300);
      await tapAndWait(tester, 'Next', 300);
      final button = tester.getCenter(find.text('Get started'));

      await tapAndWait(tester, 'Get started', 100);
      // Both show, and together they make one full screen.
      final tour = opacityOver(tester, _page3);
      final setup = opacityOver(tester, _nameStep);
      expect(tour, inExclusiveRange(0, 1));
      expect(setup, inExclusiveRange(0, 1));
      expect(tour + setup, moreOrLessEquals(1));

      // Continue is where the button was, but not yet for taps.
      await tester.tapAt(button);
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump();
      expect(find.text(_page3), findsNothing);
      expect(find.text(_nameStep), findsOneWidget);
      expect(opacityOver(tester, _nameStep), 1);
      expectNothingRuns(tester, 'after the fade');

      // Now it can be used. The next step comes at once.
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(find.text(_nameStep), findsNothing);
      expect(find.text('Which currency do you use?'), findsOneWidget);
      expect(opacityOver(tester, 'Which currency do you use?'), 1);
    });

    testWidgets('going back during the fade shows the tour at once', (
      tester,
    ) async {
      useScreen(tester);
      await launch(tester);
      await tapAndWait(tester, 'Next', 300);
      await tapAndWait(tester, 'Next', 300);
      await tapAndWait(tester, 'Get started', 100);

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text(_nameStep), findsNothing);
      expect(opacityOver(tester, _page3), 1);
    });

    testWidgets('no fade from Skip on page 1, going back, or with reduce '
        'motion', (tester) async {
      useScreen(tester);
      await launch(tester);

      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(find.text(_page1), findsNothing);
      expect(opacityOver(tester, _nameStep), 1);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text(_nameStep), findsNothing);
      expect(opacityOver(tester, _page1), 1);

      reduceMotion(tester);
      await tester.pump();
      await tapAndWait(tester, 'Next', 0);
      await tapAndWait(tester, 'Next', 0);
      await tester.tap(find.text('Get started'));
      await tester.pump();
      expect(find.text(_page3), findsNothing);
      expect(opacityOver(tester, _nameStep), 1);
    });

    testWidgets('a page plays again on coming back, and stops when the page '
        'or the app goes away', (tester) async {
      useScreen(tester);
      await launch(tester);

      await tester.tap(find.text('Next'));
      // One frame to start the page change, then page 2 comes into view.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Just started: no category has counted up yet.
      expect(find.text(_page2), findsOneWidget);
      expect(find.text('₱7,000.00'), findsNothing);
      expect(find.text('₱2,100.00'), findsNothing);

      // After 3.5 s: the finished, exact amounts.
      await tester.pump(const Duration(milliseconds: 3900));
      expect(find.text('₱7,000.00'), findsOneWidget);
      expect(find.text('₱2,800.00'), findsOneWidget);
      expect(find.text('₱2,100.00'), findsNWidgets(2));

      // Nothing replays by itself.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('₱2,100.00'), findsNWidgets(2), reason: 'held');
      }
      expectNothingRuns(tester, 'page 2');

      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_page3), findsOneWidget);
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      // Swiping back replays page 2 from the start.
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(_page2), findsOneWidget);
      expect(find.text('₱2,100.00'), findsNothing, reason: 'replaying');
      await tester.pump(const Duration(milliseconds: 3600));
      expect(find.text('₱2,100.00'), findsNWidgets(2));

      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_page3), findsOneWidget);

      // The app goes to the background: nothing runs.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      // Leaving the tour stops it for good.
      await tester.tap(find.text('Get started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.text(_page3), findsNothing);
      expect(find.text(_nameStep), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('layout', () {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('320 x 568 at text scale $scale: no overflow, buttons '
          'visible', (tester) async {
        useScreen(tester, size: const Size(320, 568));
        reduceMotion(tester);
        textScale(tester, scale);
        await launch(tester);

        const screen = Rect.fromLTWH(0, 0, 320, 568);
        void expectOnScreen(String text) {
          final rect = tester.getRect(find.text(text));
          expect(screen.contains(rect.topLeft), isTrue, reason: text);
          expect(screen.contains(rect.bottomRight), isTrue, reason: text);
        }

        expectOnScreen('Skip');
        expectOnScreen('Next');
        await tap(tester, 'Next');
        expectOnScreen('Next');
        await tap(tester, 'Next');
        expectOnScreen('Get started');
        await tap(tester, 'Get started');
        expect(find.text(_nameStep), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('semantics', () {
    testWidgets('headings, descriptions, and page count are read; the '
        'illustration is not', (tester) async {
      final handle = tester.ensureSemantics();
      useScreen(tester);
      reduceMotion(tester);
      await launch(tester);

      expect(
        tester.getSemantics(find.text(_page1)),
        isSemantics(label: _page1, isHeader: true),
      );
      expect(
        find.bySemanticsLabel(RegExp('^A simple way to plan your money')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Page 1 of 3'), findsOneWidget);

      await tap(tester, 'Next');
      expect(
        tester.getSemantics(find.text(_page2)),
        isSemantics(label: _page2, isHeader: true),
      );
      expect(find.bySemanticsLabel('Page 2 of 3'), findsOneWidget);
      expect(find.byType(TourDemoFrame), findsOneWidget);
      // The demo's text is drawn, but screen readers skip it.
      expect(find.text('Total income'), findsOneWidget);
      expect(find.bySemanticsLabel('Total income'), findsNothing);
      expect(find.bySemanticsLabel('₱14,000.00'), findsNothing);

      await tap(tester, 'Next');
      expect(find.bySemanticsLabel('Page 3 of 3'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Log an expense')), findsOneWidget);
      expect(find.bySemanticsLabel('Lunch'), findsNothing);
      handle.dispose();
    });
  });
}
