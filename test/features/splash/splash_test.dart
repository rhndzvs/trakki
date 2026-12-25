import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_motion.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/models/app_theme_mode.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/welcome_demo.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/features/splash/presentation/widgets/splash_gate.dart';
import 'package:trakki/features/splash/presentation/widgets/splash_scene.dart';
import 'package:trakki/shared/widgets/display/profile_avatar.dart';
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
    /// [settings] stands for the saved onboarding setting.
    Future<int Function()> pumpGate(
      WidgetTester tester, {
      bool onboardingDone = false,
      ValueNotifier<bool?>? settings,
    }) async {
      var taps = 0;
      final setting = settings ?? ValueNotifier<bool?>(onboardingDone);
      addTearDown(setting.dispose);
      useScreen(tester);
      tester.binding.resetFirstFrameSent();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ValueListenableBuilder<bool?>(
            valueListenable: setting,
            builder: (context, done, child) =>
                SplashGate(onboardingDone: done, child: child!),
            child: child,
          ),
          home: Center(
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Under the splash'),
            ),
          ),
        ),
      );
      if (setting.value != null) await waitForFirstFrame(tester);
      return () => taps;
    }

    /// Gives the pictures time to load, without moving the clock.
    Future<void> loadPictures(WidgetTester tester) async {
      for (var i = 0; i < 50; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    /// Where the parts of the finished lockup are.
    Map<String, Rect> lockup(WidgetTester tester) => {
      for (final name in ['peek', for (var i = 0; i < 6; i++) 'letter_$i'])
        name: tester.getRect(_picture(name)),
    };

    /// How solid the whole splash is: below 1 only during the fade out.
    double splashOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: _splash, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;

    void expectNoStandingPig() {
      for (final name in ['pig_open', 'pig_happy', 'pig_arms', 'coin']) {
        expect(_picture(name), findsNothing);
      }
    }

    testWidgets('after onboarding: the finished logo, hold, fade out', (
      tester,
    ) async {
      await pumpGate(tester, onboardingDone: true);

      // Finished, solid, and in place from the first frame.
      final place = Rect.fromCenter(
        center: const Offset(180, 390),
        width: AppSplashSize.lockup.width,
        height: AppSplashSize.lockup.height,
      );
      final first = lockup(tester);
      expect(first.values, everyElement(place));
      expect(splashOpacity(tester), 1);
      expectNoStandingPig();

      // Nothing moves until 0.6 s.
      for (var ms = 0; ms < 590; ms += 59) {
        await tester.pump(const Duration(milliseconds: 59));
        expect(lockup(tester), first);
        expect(splashOpacity(tester), 1);
        expectNoStandingPig();
      }

      // Then the 0.2 s fade.
      await pumpPast(tester, const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 100));
      expect(splashOpacity(tester), moreOrLessEquals(0.5, epsilon: 0.05));
      expect(lockup(tester), first);
      await pumpPast(tester, const Duration(milliseconds: 100));
      expect(_splash, findsNothing);
    });

    testWidgets('after onboarding: a tap skips the logo', (tester) async {
      final taps = await pumpGate(tester, onboardingDone: true);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tapAt(const Offset(180, 390));
      await tester.pump();
      await pumpPast(tester, AppSplashMotion.fadeOut);
      expect(_splash, findsNothing);
      expect(taps(), 0);
    });

    for (final done in [true, false]) {
      testWidgets('waits for a late setting (onboarding done: $done)', (
        tester,
      ) async {
        final setting = ValueNotifier<bool?>(null);
        await pumpGate(tester, settings: setting);
        await loadPictures(tester);
        expect(tester.binding.sendFramesToEngine, isFalse);

        setting.value = done;
        await tester.pump();
        expect(tester.binding.sendFramesToEngine, isTrue);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(_picture('peek'), done ? findsOneWidget : findsNothing);
        expect(_picture('pig_open'), done ? findsNothing : findsOneWidget);
        await tester.pumpAndSettle();
        expect(_splash, findsNothing);
      });
    }

    // The settings hold the theme too, so an early frame could be in the
    // wrong one.
    testWidgets('reduce motion waits for a late setting too', (tester) async {
      reduceMotion(tester);
      final setting = ValueNotifier<bool?>(null);
      await pumpGate(tester, settings: setting);
      await loadPictures(tester);
      expect(tester.binding.sendFramesToEngine, isFalse);

      setting.value = true;
      await tester.pump();
      expect(tester.binding.sendFramesToEngine, isTrue);
      await tester.pump();
      expect(_picture('peek'), findsOneWidget);
      await pumpPast(tester, AppSplashMotion.logoHold);
      expect(_splash, findsNothing);
    });

    testWidgets('settings that never load end in the short logo', (
      tester,
    ) async {
      await pumpGate(tester, settings: ValueNotifier<bool?>(null));
      await loadPictures(tester);
      expect(tester.binding.sendFramesToEngine, isFalse);

      await pumpPast(tester, AppSplashMotion.maxSettingsWait);
      expect(tester.binding.sendFramesToEngine, isTrue);
      await tester.pump(const Duration(milliseconds: 400));
      expect(_picture('peek'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(_splash, findsNothing);
    });

    testWidgets('a setting that changes later never replays it', (
      tester,
    ) async {
      final setting = ValueNotifier<bool?>(false);
      await pumpGate(tester, settings: setting);
      await tester.pump(const Duration(milliseconds: 1000));

      // Mid-animation: it keeps playing.
      setting.value = true;
      await tester.pump();
      expect(_picture('pig_happy'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(_splash, findsNothing);
      setting.value = false;
      await tester.pump();
      expect(_splash, findsNothing);
    });

    testWidgets('first launch: starts blank, plays, then disappears', (
      tester,
    ) async {
      await pumpGate(tester);

      // Blank, like the native splash: the pig is still below the screen.
      const center = Offset(180, 390);
      for (final name in ['pig_open', 'pig_arms']) {
        expect(tester.getSize(_picture(name)), const Size.square(288));
        expect(
          tester.getRect(_picture(name)).top,
          greaterThanOrEqualTo(_screen.height),
        );
      }
      expect(_picture('coin'), findsNothing);
      expect(_picture('pig_happy'), findsNothing);
      expect(_picture('peek'), findsNothing);

      // 0.1 s: on its way up, without the coin.
      await tester.pump(const Duration(milliseconds: 100));
      final rising = tester.getCenter(_picture('pig_open')).dy;
      expect(rising, lessThan(_screen.height));
      expect(rising, greaterThan(center.dy));
      expect(_picture('coin'), findsNothing);

      // 0.36 s: in place.
      await tester.pump(const Duration(milliseconds: 260));
      for (final name in ['pig_open', 'pig_arms']) {
        expect(tester.getCenter(_picture(name)), center);
      }
      expect(_picture('coin'), findsNothing);

      // 0.51 s: the coin starts from above the screen.
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.getRect(_picture('coin')).bottom, lessThan(10));

      // 1.0 s: the coin has landed and the pig is happy.
      await tester.pump(const Duration(milliseconds: 490));
      expect(tester.getCenter(_picture('coin')), center);
      expect(_picture('pig_happy'), findsOneWidget);
      expect(_picture('pig_open'), findsNothing);

      // 1.225 s: the top of the hop.
      await tester.pump(const Duration(milliseconds: 225));
      expect(
        tester.getCenter(_picture('pig_happy')).dy,
        moreOrLessEquals(center.dy - AppSplashSize.hop, epsilon: 0.1),
      );

      // 2.26 s: the finished lockup.
      await tester.pump(const Duration(milliseconds: 1035));
      expectNoStandingPig();
      final finished = lockup(tester);
      for (final rect in finished.values) {
        expect(rect.size, AppSplashSize.lockup);
        expect(rect.center.dy, moreOrLessEquals(center.dy));
      }

      // It holds, solid and still, until 3.25 s.
      await tester.pump(const Duration(milliseconds: 980));
      expect(lockup(tester), finished);
      expect(splashOpacity(tester), 1);

      // Then the 0.2 s fade.
      await pumpPast(tester, const Duration(milliseconds: 10));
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

    for (final done in [true, false]) {
      testWidgets('reduce motion shows the still lockup for 0.6 s '
          '(onboarding done: $done)', (tester) async {
        reduceMotion(tester);
        await pumpGate(tester, onboardingDone: done);

        final start = lockup(tester);
        expectNoStandingPig();

        await tester.pump(const Duration(milliseconds: 300));
        expect(lockup(tester), start);
        await tester.pump(const Duration(milliseconds: 290));
        expect(lockup(tester), start);

        await pumpPast(tester, const Duration(milliseconds: 10));
        expect(_splash, findsNothing);
      });
    }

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

    for (final palette in [AppPalette.light, AppPalette.dark]) {
      testWidgets('continues on the native splash color: '
          '${palette.brightness.name}', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue =
            palette.brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await launch(tester, showSplash: true);
        await waitForFirstFrame(tester);

        final background = tester.widget<ColoredBox>(
          find.ancestor(of: _splash, matching: find.byType(ColoredBox)).first,
        );
        expect(background.color, palette.surface0);
      });
    }

    for (final reduced in [false, true]) {
      for (final (choice, phone, palette) in [
        (AppThemeMode.dark, Brightness.light, AppPalette.dark),
        (AppThemeMode.light, Brightness.dark, AppPalette.light),
      ]) {
        testWidgets('the first frame is ${choice.name} on a ${phone.name} '
            'phone (reduce motion: $reduced)', (tester) async {
          await tester.runAsync(
            () => LocalSettingsRepository(
              db,
              uuid: const Uuid(),
              clock: _clock,
            ).update(themeMode: choice),
          );
          tester.platformDispatcher.platformBrightnessTestValue = phone;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          if (reduced) reduceMotion(tester);
          await launch(tester, showSplash: true);

          // One pump at a time, so nothing is missed: the first frame that
          // reaches the screen must already have the chosen color.
          for (var i = 0; i < 200 && !tester.binding.sendFramesToEngine; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump();
          }
          expect(tester.binding.sendFramesToEngine, isTrue);
          final background = tester.widget<ColoredBox>(
            find.ancestor(of: _splash, matching: find.byType(ColoredBox)).first,
          );
          expect(background.color, palette.surface0);
        });
      }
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

      // Onboarding is saved as done, so the still logo shows at once.
      expect(_picture('peek'), findsOneWidget);
      expect(_picture('pig_open'), findsNothing);
      await pumpPast(tester, AppSplashMotion.logoHold);
      await pumpPast(tester, AppSplashMotion.fadeOut);
      expect(_splash, findsNothing);
      await settleDatabase(tester);
      expect(_splash, findsNothing);
      expect(find.byType(AppShell), findsOneWidget);

      for (final target in [
        find.text('Budget'),
        find.text('Home'),
        find.byType(ProfileAvatar),
        find.text('Currency'),
      ]) {
        await tester.tap(target.last);
        await tester.pump();
        expect(_splash, findsNothing);
        await settleDatabase(tester);
        expect(_splash, findsNothing);
      }
    });

    testWidgets('the intro tour starts only after it', (tester) async {
      await launch(tester, showSplash: true);
      await waitForFirstFrame(tester);
      Duration elapsed() => tester
          .widget<WelcomeDemo>(find.byType(WelcomeDemo))
          .clock
          .elapsed
          .value;

      // The app has loaded underneath, but page 1 has not started playing.
      for (var i = 0; i < 24; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
      // Onboarding is not done, so this is the full animation: at 1.2 s the
      // short logo would be gone.
      expect(_splash, findsOneWidget);
      expect(_picture('pig_happy'), findsOneWidget);
      expect(elapsed(), Duration.zero);

      await tester.tapAt(const Offset(180, 390));
      await tester.pump();
      await pumpPast(tester, AppSplashMotion.fadeOut);
      await tester.pump(const Duration(seconds: 1));
      expect(_splash, findsNothing);
      expect(elapsed(), greaterThan(Duration.zero));
    });
  });

  test('Android never darkens the splash in dark mode', () {
    const res = 'android/app/src/main/res';
    final styles = File('$res/values/styles.xml').readAsStringSync();
    final base = RegExp(
      '<style name="TrakkiBase".*?</style>',
      dotAll: true,
    ).firstMatch(styles)!.group(0)!;
    expect(base, contains(RegExp('android:forceDarkAllowed"[^>]*>false<')));

    // Every launch and normal theme must inherit it.
    for (final file in ['values', 'values-v31']) {
      final xml = File('$res/$file/styles.xml').readAsStringSync();
      final themes = RegExp(
        '<style name="(?:Launch|Normal)Theme" parent="([^"]+)"',
      ).allMatches(xml);
      expect(themes, isNotEmpty);
      expect(themes.map((m) => m.group(1)), everyElement('TrakkiBase'));
    }

    // A style in a night folder would hide values-v31, so there is one night
    // folder and it only changes values.
    final night = Directory(res)
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path.replaceAll(r'\', '/'))
        .where((path) => path.contains('night'))
        .toList();
    expect(
      night.map((path) => path.split('/res/').last),
      unorderedEquals(['values-night/colors.xml', 'values-night/bools.xml']),
    );
    for (final path in night) {
      expect(File(path).readAsStringSync(), isNot(contains('<style')));
    }
  });

  test('the bar icons stand out before Flutter starts', () {
    const res = 'android/app/src/main/res';
    final styles = File('$res/values/styles.xml').readAsStringSync();
    for (final item in ['windowLightStatusBar', 'windowLightNavigationBar']) {
      expect(
        styles,
        contains(RegExp('android:$item"[^>]*>@bool/light_system_bars<')),
      );
    }
    for (final (folder, value) in [('values', true), ('values-night', false)]) {
      expect(
        File('$res/$folder/bools.xml').readAsStringSync(),
        contains('<bool name="light_system_bars">$value</bool>'),
      );
    }
  });

  test('the native splash has no picture', () {
    final res = Directory('android/app/src/main/res');
    String read(String path) => File('${res.path}/$path').readAsStringSync();

    for (final folder in ['drawable', 'drawable-v21']) {
      final xml = read('$folder/launch_background.xml');
      expect(
        xml,
        contains('<item android:drawable="@color/splash_background"'),
      );
      expect(RegExp('<item').allMatches(xml), hasLength(1));
      expect(xml, isNot(contains('<bitmap')));
    }

    // Android 12 and later show the launcher icon when none is set.
    expect(
      read('values-v31/styles.xml'),
      allOf(
        contains(
          'android:windowSplashScreenBackground">@color/splash_background<',
        ),
        contains(
          'android:windowSplashScreenAnimatedIcon">@drawable/splash_empty<',
        ),
      ),
    );
    final empty = read('drawable/splash_empty.xml');
    expect(RegExp('android:color="([^"]+)"').allMatches(empty), hasLength(1));
    expect(empty, contains('android:color="@android:color/transparent"'));

    final leftovers = res
        .listSync(recursive: true)
        .where((entry) => entry.path.contains('splash_pig'));
    expect(leftovers, isEmpty);
  });

  test('the native splash color is surface0, in light and in dark', () {
    for (final (folder, palette) in [
      ('values', AppPalette.light),
      ('values-night', AppPalette.dark),
    ]) {
      final xml = File('android/app/src/main/res/$folder/colors.xml')
          .readAsStringSync();
      final hex = RegExp(
        '<color name="splash_background">#([0-9A-F]{6})</color>',
      ).firstMatch(xml)!.group(1)!;
      expect(
        Color(int.parse('FF$hex', radix: 16)),
        palette.surface0,
        reason: folder,
      );
    }
  });
}
