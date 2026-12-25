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

/// A splash picture by file name, for example `peek`.
Finder _picture(String name) => find.byWidgetPredicate((widget) {
  if (widget is! Image) return false;
  final image = widget.image;
  final source = image is ResizeImage ? image.imageProvider : image;
  return source is AssetImage && source.assetName == 'assets/brand/$name.png';
});

final Finder _splash = find.byType(SplashScene);

/// Where every part of the finished logo sits: the center of the screen.
final Rect _place = Rect.fromCenter(
  center: _screen.center(Offset.zero),
  width: 300,
  height: 240,
);

/// Where the parts of the logo are now.
Map<String, Rect> _logo(WidgetTester tester) => {
  for (final name in ['peek', for (var i = 0; i < 6; i++) 'letter_$i'])
    name: tester.getRect(_picture(name)),
};

/// How solid a letter is.
double _letterOpacity(WidgetTester tester, int index) => tester
    .widget<Opacity>(
      find
          .ancestor(
            of: _picture('letter_$index'),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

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
    /// [settingsReady] says when the saved settings are there.
    Future<int Function()> pumpGate(
      WidgetTester tester, {
      ValueNotifier<bool>? settingsReady,
    }) async {
      var taps = 0;
      final ready = settingsReady ?? ValueNotifier(true);
      addTearDown(ready.dispose);
      useScreen(tester);
      tester.binding.resetFirstFrameSent();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ValueListenableBuilder<bool>(
            valueListenable: ready,
            builder: (context, isReady, child) =>
                SplashGate(settingsReady: isReady, child: child!),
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
      if (ready.value) await waitForFirstFrame(tester);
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

    /// How solid the whole splash is: below 1 only during the fade out.
    double splashOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: _splash, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;

    /// Every part is in its final place, up to a rounding error.
    void expectFinished(WidgetTester tester) {
      for (final rect in _logo(tester).values) {
        expect(rect, rectMoreOrLessEquals(_place, epsilon: 0.01));
      }
      for (var i = 0; i < 6; i++) {
        expect(_letterOpacity(tester, i), 1);
      }
    }

    test('takes at most 1 second', () {
      expect(
        AppSplashMotion.total + AppSplashMotion.fadeOut,
        lessThanOrEqualTo(const Duration(seconds: 1)),
      );
    });

    testWidgets('the logo pops in at once, holds, then fades out', (
      tester,
    ) async {
      await pumpGate(tester);

      // The first frame: the pig is still behind the word, which is hidden.
      expect(
        _logo(tester)['peek']!.top,
        greaterThanOrEqualTo(
          _place.top + _place.height * AppSplashSize.peekClip,
        ),
      );
      for (var i = 0; i < 6; i++) {
        expect(_letterOpacity(tester, i), 0);
      }

      // One frame later both already move.
      final start = _logo(tester);
      await tester.pump(const Duration(milliseconds: 16));
      expect(_logo(tester)['peek']!.top, lessThan(start['peek']!.top));
      expect(_letterOpacity(tester, 0), greaterThan(0));
      expect(_letterOpacity(tester, 5), 0);

      // 0.36 s: the pig is in place, and the last letter is still coming.
      await tester.pump(const Duration(milliseconds: 344));
      expect(
        _logo(tester)['peek'],
        rectMoreOrLessEquals(_place, epsilon: 0.01),
      );
      expect(_letterOpacity(tester, 5), lessThan(1));

      // 0.61 s: finished. It holds, solid and still, until 0.8 s.
      await tester.pump(const Duration(milliseconds: 250));
      expectFinished(tester);
      await tester.pump(const Duration(milliseconds: 180));
      expectFinished(tester);
      expect(splashOpacity(tester), 1);

      // Then the 0.2 s fade.
      await pumpPast(tester, const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 100));
      expect(splashOpacity(tester), moreOrLessEquals(0.5, epsilon: 0.05));
      expectFinished(tester);
      await pumpPast(tester, const Duration(milliseconds: 100));
      expect(_splash, findsNothing);
      expect(find.text('Under the splash'), findsOneWidget);
    });

    // The settings hold the theme, so an early frame could be in the wrong
    // one.
    for (final reduced in [false, true]) {
      testWidgets('waits for late settings (reduce motion: $reduced)', (
        tester,
      ) async {
        if (reduced) reduceMotion(tester);
        final ready = ValueNotifier(false);
        await pumpGate(tester, settingsReady: ready);
        await loadPictures(tester);
        expect(tester.binding.sendFramesToEngine, isFalse);

        ready.value = true;
        await tester.pump();
        expect(tester.binding.sendFramesToEngine, isTrue);
        await tester.pump();
        expect(_letterOpacity(tester, 5), reduced ? 1 : 0);
        await tester.pumpAndSettle();
        expect(_splash, findsNothing);
      });
    }

    testWidgets('plays even when the settings never load', (tester) async {
      await pumpGate(tester, settingsReady: ValueNotifier(false));
      await loadPictures(tester);
      expect(tester.binding.sendFramesToEngine, isFalse);

      await pumpPast(tester, AppSplashMotion.maxSettingsWait);
      expect(tester.binding.sendFramesToEngine, isTrue);
      expect(_letterOpacity(tester, 5), 0);
      await tester.pump(const Duration(milliseconds: 610));
      expectFinished(tester);
      await tester.pumpAndSettle();
      expect(_splash, findsNothing);
    });

    testWidgets('settings that change later never replay it', (tester) async {
      final ready = ValueNotifier(true);
      await pumpGate(tester, settingsReady: ready);
      await tester.pump(const Duration(milliseconds: 610));

      // While it plays: it keeps its place.
      ready.value = false;
      await tester.pump();
      expectFinished(tester);

      await tester.pumpAndSettle();
      expect(_splash, findsNothing);
      ready.value = true;
      await tester.pump();
      expect(_splash, findsNothing);
    });

    testWidgets('returning from the background never replays it', (
      tester,
    ) async {
      await pumpGate(tester);
      await tester.pumpAndSettle();
      expect(_splash, findsNothing);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
        expect(_splash, findsNothing);
      }
      await tester.pump(const Duration(milliseconds: 100));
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

    testWidgets('reduce motion shows the finished logo, still, for 0.6 s', (
      tester,
    ) async {
      reduceMotion(tester);
      await pumpGate(tester);

      expectFinished(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expectFinished(tester);
      await tester.pump(const Duration(milliseconds: 290));
      expectFinished(tester);
      expect(splashOpacity(tester), 1);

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

    for (final done in [false, true]) {
      testWidgets('plays the same animation (onboarding done: $done)', (
        tester,
      ) async {
        if (done) {
          await tester.runAsync(
            () => LocalSettingsRepository(
              db,
              uuid: const Uuid(),
              clock: _clock,
            ).update(onboardingDone: true),
          );
        }
        await launch(tester, showSplash: true);
        await waitForFirstFrame(tester);

        // The start, the middle, and the finished logo.
        expect(_letterOpacity(tester, 0), 0);
        await tester.pump(const Duration(milliseconds: 200));
        expect(_letterOpacity(tester, 0), 1);
        expect(_letterOpacity(tester, 5), 0);
        await tester.pump(const Duration(milliseconds: 410));
        expect(_letterOpacity(tester, 5), 1);
        for (final rect in _logo(tester).values) {
          expect(rect, rectMoreOrLessEquals(_place, epsilon: 0.01));
        }
        await pumpPast(tester, const Duration(milliseconds: 190));
        expect(_splash, findsOneWidget);
        await pumpPast(tester, AppSplashMotion.fadeOut);
        expect(_splash, findsNothing);
      });
    }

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
        await tester.pump(const Duration(milliseconds: 25));
      }
      expect(_splash, findsOneWidget);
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
