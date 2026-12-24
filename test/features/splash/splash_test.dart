import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_motion.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/welcome_demo.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/features/splash/presentation/widgets/splash_gate.dart';
import 'package:trakki/features/splash/presentation/widgets/splash_scene.dart';
import 'package:uuid/uuid.dart';

import '../../data/test_harness.dart';
import '../../support/app_test_cleanup.dart';

// Midday UTC, so the phone's local day is Nov 20 in any common time zone.
final DateTime _now = DateTime.utc(2026, 11, 20, 12);
DateTime _clock() => _now;

const Size _screen = Size(360, 780);

/// A splash picture by file name, for example `coin`.
Finder _picture(String name) => find.byWidgetPredicate((widget) {
  if (widget is! Image) return false;
  final image = widget.image;
  final source = image is ResizeImage ? image.imageProvider : image;
  return source is AssetImage && source.assetName == 'assets/brand/$name.png';
});

final Finder _splash = find.byType(SplashScene);

void main() {
  setUp(() {
    // Pictures left by an earlier test would skip the loading part.
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  void useScreen(WidgetTester tester) {
    tester.view.physicalSize = _screen * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  /// Waits for the pictures, without moving the clock, until the first frame
  /// is on screen and the timeline is at zero.
  Future<void> waitForFirstFrame(WidgetTester tester) async {
    // The app loads its text first, so the gate can be a frame late.
    for (var i = 0; i < 5 && _splash.evaluate().isEmpty; i++) {
      await tester.pump();
    }
    expect(_splash, findsOneWidget);
    expect(
      tester.binding.sendFramesToEngine,
      isFalse,
      reason: 'the native splash stays until the pictures are ready',
    );
    for (var i = 0; i < 200 && !tester.binding.sendFramesToEngine; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(tester.binding.sendFramesToEngine, isTrue);
    await tester.pump();
    await tester.pump();
  }

  /// An animation ends on the first frame after its duration, not on it.
  Future<void> pumpPast(WidgetTester tester, Duration duration) async {
    await tester.pump(duration + const Duration(milliseconds: 1));
    await tester.pump();
  }

  group('gate', () {
    /// The splash over one button. Returns how often the button was tapped.
    Future<int Function()> pumpGate(WidgetTester tester) async {
      var taps = 0;
      useScreen(tester);
      tester.binding.resetFirstFrameSent();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => SplashGate(child: child!),
          home: Center(
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Under the splash'),
            ),
          ),
        ),
      );
      await waitForFirstFrame(tester);
      return () => taps;
    }

    testWidgets('starts on the native splash, plays, then disappears', (
      tester,
    ) async {
      await pumpGate(tester);

      // The native splash: open eyes and arms, 288 dp, centered on the full
      // screen, with the coin still above the top edge.
      const center = Offset(180, 390);
      for (final name in ['pig_open', 'pig_arms']) {
        expect(tester.getSize(_picture(name)), const Size.square(288));
        expect(tester.getCenter(_picture(name)), center);
      }
      expect(tester.getRect(_picture('coin')).bottom, lessThanOrEqualTo(0));
      expect(_picture('pig_happy'), findsNothing);
      expect(_picture('peek'), findsNothing);

      // 0.65 s: the coin has landed and the pig is happy.
      await tester.pump(const Duration(milliseconds: 650));
      expect(tester.getCenter(_picture('coin')), center);
      expect(_picture('pig_happy'), findsOneWidget);
      expect(_picture('pig_open'), findsNothing);

      // 0.875 s: the top of the hop.
      await tester.pump(const Duration(milliseconds: 225));
      expect(
        tester.getCenter(_picture('pig_happy')).dy,
        moreOrLessEquals(center.dy - AppSplashSize.hop, epsilon: 0.1),
      );

      // 2.0 s: the finished lockup.
      await tester.pump(const Duration(milliseconds: 1125));
      expect(_picture('pig_happy'), findsNothing);
      for (final name in ['peek', for (var i = 0; i < 6; i++) 'letter_$i']) {
        expect(tester.getSize(_picture(name)), AppSplashSize.lockup);
        expect(tester.getCenter(_picture(name)).dy, moreOrLessEquals(390));
      }

      // 2.1 s, then the 0.2 s fade.
      await pumpPast(tester, const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_splash, findsOneWidget);
      await pumpPast(tester, const Duration(milliseconds: 100));
      expect(_splash, findsNothing);
      expect(find.text('Under the splash'), findsOneWidget);
    });

    testWidgets('a tap skips it and does not reach the app', (tester) async {
      final taps = await pumpGate(tester);
      final button = tester.getCenter(find.text('Under the splash'));

      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(button);
      await tester.pump();
      // Still fading: taps stay blocked.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(button);
      expect(_splash, findsOneWidget);
      await pumpPast(tester, const Duration(milliseconds: 100));

      expect(_splash, findsNothing);
      expect(taps(), 0);
      await tester.tapAt(button);
      expect(taps(), 1);
    });

    testWidgets('reduce motion shows the still lockup for 0.6 s', (
      tester,
    ) async {
      reduceMotion(tester);
      await pumpGate(tester);

      Map<String, Rect> places() => {
        for (final name in ['peek', for (var i = 0; i < 6; i++) 'letter_$i'])
          name: tester.getRect(_picture(name)),
      };
      final start = places();
      expect(_picture('pig_open'), findsNothing);
      expect(_picture('coin'), findsNothing);

      await tester.pump(const Duration(milliseconds: 300));
      expect(places(), start);
      await tester.pump(const Duration(milliseconds: 290));
      expect(places(), start);

      await pumpPast(tester, const Duration(milliseconds: 10));
      expect(_splash, findsNothing);
    });

    testWidgets('screen readers get one "Trakki" and nothing underneath', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpGate(tester);

      expect(find.semantics.byLabel('Trakki'), findsOne);
      expect(find.semantics.byLabel('Under the splash'), findsNothing);

      await pumpPast(tester, AppSplashMotion.total);
      await pumpPast(tester, AppSplashMotion.fadeOut);
      expect(find.semantics.byLabel('Trakki'), findsNothing);
      expect(find.semantics.byLabel('Under the splash'), findsOne);
      semantics.dispose();
    });
  });

  group('app', () {
    late AppDatabase db;

    setUp(() {
      db = openTestDatabase();
      closeDatabaseOnTearDown(db);
    });

    Future<void> launch(WidgetTester tester, {bool? showSplash}) async {
      useScreen(tester);
      tester.binding.resetFirstFrameSent();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(_clock),
          ],
          child: showSplash == null
              ? const TrakkiApp()
              : TrakkiApp(showSplash: showSplash),
        ),
      );
      unmountOnTearDown(tester);
    }

    testWidgets('is off unless it is turned on', (tester) async {
      await launch(tester);
      await settleDatabase(tester);
      expect(find.byType(SplashGate), findsNothing);
    });

    testWidgets('does not replay when navigating', (tester) async {
      await tester.runAsync(
        () => LocalSettingsRepository(
          db,
          uuid: const Uuid(),
          clock: _clock,
        ).update(onboardingDone: true),
      );
      await launch(tester, showSplash: true);
      await waitForFirstFrame(tester);
      expect(_splash, findsOneWidget);

      await pumpPast(tester, AppSplashMotion.total);
      await pumpPast(tester, AppSplashMotion.fadeOut);
      await settleDatabase(tester);
      expect(_splash, findsNothing);
      expect(find.byType(AppShell), findsOneWidget);

      for (final target in ['Budget', 'Settings', 'Currency']) {
        await tester.tap(find.text(target).last);
        await tester.pump();
        expect(_splash, findsNothing);
        await settleDatabase(tester);
        expect(_splash, findsNothing);
      }
    });

    testWidgets('the intro tour starts only after it', (tester) async {
      await launch(tester, showSplash: true);
      await waitForFirstFrame(tester);
      int step() => tester.widget<WelcomeDemo>(find.byType(WelcomeDemo)).step;

      // The app has loaded underneath, but page 1 has not started playing.
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(_splash, findsOneWidget);
      expect(step(), 0);

      await tester.tapAt(const Offset(180, 390));
      await tester.pump();
      await pumpPast(tester, AppSplashMotion.fadeOut);
      await tester.pump(const Duration(seconds: 1));
      expect(_splash, findsNothing);
      expect(step(), greaterThan(0));
    });
  });

  test('the native splash color is surface0', () {
    final xml = File('android/app/src/main/res/values/colors.xml')
        .readAsStringSync();
    final hex = RegExp('<color name="splash_background">#([0-9A-F]{6})</color>')
        .firstMatch(xml)!
        .group(1)!;
    expect(Color(int.parse('FF$hex', radix: 16)), AppColors.surface0);
  });
}
