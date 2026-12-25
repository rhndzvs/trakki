import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_motion.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/usecases/finish_onboarding.dart';
import 'package:trakki/features/onboarding/presentation/providers/setup_celebration_provider.dart';
import 'package:trakki/features/onboarding/presentation/screens/all_set_screen.dart';
import 'package:trakki/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:trakki/features/onboarding/presentation/widgets/all_set/cheer_guide.dart';
import 'package:trakki/features/onboarding/presentation/widgets/all_set/cheer_pose.dart';
import 'package:trakki/features/onboarding/presentation/widgets/all_set/confetti.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide_images.dart';
import 'package:trakki/features/shell/presentation/app_shell.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';

import '../../data/test_harness.dart';
import '../../support/app_fonts.dart';
import '../../support/app_test_cleanup.dart';

// The pig never stops jumping, so nothing here may use `pumpAndSettle`: it
// waits for every animation to end.

DateTime _clock() => DateTime.utc(2026, 11, 20, 12);
Duration _ms(int ms) => Duration(milliseconds: ms);

const String _headline = "You're all set!";

/// A save that throws, or says setup was already done.
class _NoSave implements FinishOnboarding {
  _NoSave({required this.throws});

  final bool throws;

  @override
  Future<bool> call(OnboardingChoices choices) async =>
      throws ? throw StateError('disk full') : false;
}

void main() {
  setUpAll(loadAppFonts);

  void useScreen(
    WidgetTester tester, {
    Size size = const Size(360, 780),
    double scale = 1,
    bool reduceMotion = false,
  }) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final platform = tester.platformDispatcher
      ..textScaleFactorTestValue = scale
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: reduceMotion,
      );
    addTearDown(platform.clearTextScaleFactorTestValue);
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
  }

  group('jump', () {
    // At each keyframe: lift, scale x, scale y, arm, shadow.
    CheerPose at(double share) => CheerPose.at(AppCheerMotion.cycle * share);

    void expectPose(double share, {double? lift, double? x, double? y}) {
      final pose = at(share);
      if (lift != null) expect(pose.lift, closeTo(lift, 0.01));
      if (x != null) expect(pose.scaleX, closeTo(x, 0.001));
      if (y != null) expect(pose.scaleY, closeTo(y, 0.001));
    }

    test('follows the keyframes', () {
      expectPose(0, lift: 0, x: 1, y: 1);
      expectPose(0.12, lift: 0, x: 1.08, y: 0.90);
      expectPose(0.40, lift: 51, x: 0.95, y: 1.06);
      expectPose(0.68, lift: 0, x: 1.09, y: 0.89);
      expectPose(0.82, lift: 0, x: 0.98, y: 1.02);
      expectPose(0.99999, lift: 0, x: 1, y: 1);
    });

    test('arms swing up and the shadow shrinks at the top', () {
      expect(at(0).armDegrees, -8);
      expect(at(0.4).armDegrees, closeTo(16, 0.01));
      expect(at(0.99999).armDegrees, closeTo(-8, 0.01));
      expect(at(0).shadow, 1);
      expect(at(0.4).shadow, closeTo(0.6, 0.001));
      expect(at(0.68).shadow, closeTo(1, 0.001));
      expect(at(0.9).shadow, 1);
    });

    test('loops every 900 ms', () {
      for (final ms in [0, 200, 360, 700]) {
        expect(CheerPose.at(_ms(ms + 9000)).lift, CheerPose.at(_ms(ms)).lift);
      }
    });

    testWidgets('the arms mirror each other', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: CheerGuide(pose: CheerPose(armDegrees: 16))),
        ),
      );
      double turn(String layer) {
        final picture = find.byWidgetPredicate(
          (w) =>
              w is TourGuidePicture &&
              ((w.image as ResizeImage).imageProvider as AssetImage).assetName
                  .endsWith('$layer.png'),
        );
        final transform = tester.widget<Transform>(
          find.ancestor(of: picture, matching: find.byType(Transform)).first,
        );
        // The sine of the angle: positive is clockwise.
        return transform.transform.entry(1, 0);
      }

      expect(turn(CheerGuide.armLeft), greaterThan(0.2));
      expect(turn(CheerGuide.armRight), -turn(CheerGuide.armLeft));
    });
  });

  group('confetti', () {
    final pieces = ConfettiPiece.burst();

    test('100 pieces, half from each bottom corner', () {
      expect(pieces, hasLength(100));
      expect(pieces.where((p) => p.fromLeft), hasLength(50));
      for (final piece in pieces) {
        final corner = Offset(piece.fromLeft ? 0 : 1, 1);
        expect(piece.at(piece.start)!.place, corner);
        // Up and toward the middle.
        expect((piece.peak - corner).dx.sign, piece.fromLeft ? 1 : -1);
      }
      expect({for (final p in pieces) p.color}.length, greaterThan(4));
      expect({for (final p in pieces) p.isDot}, {true, false});
    });

    test('spreads across the whole upper two thirds', () {
      for (var row = 0; row < 4; row++) {
        for (var column = 0; column < 4; column++) {
          final cell = Rect.fromLTWH(column / 4, row / 6, 1 / 4, 1 / 6);
          expect(
            pieces.where((p) => cell.contains(p.peak)),
            isNotEmpty,
            reason: '$cell',
          );
        }
      }
      for (final piece in pieces) {
        expect(piece.peak.dy, inInclusiveRange(0, 2 / 3));
        expect(piece.at(piece.start + piece.rise)!.place, piece.peak);
      }
    });

    test('falls and fades, and all of it is gone at 3 s', () {
      for (final piece in pieces) {
        final last = piece.at(piece.end - _ms(1))!;
        expect(last.place.dy, greaterThan(piece.peak.dy));
        expect(last.opacity, lessThan(0.01));
        expect(piece.at(const Duration(seconds: 3)), isNull);
      }
    });
  });

  test('a restore ends the celebration', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(setupCelebrationProvider), isFalse);
    container.read(setupCelebrationProvider.notifier).start();
    expect(container.read(setupCelebrationProvider), isTrue);
    container.read(dataEpochProvider.notifier).dataReplaced();
    expect(container.read(setupCelebrationProvider), isFalse);
  });

  group('the screen alone', () {
    Future<void> pumpScreen(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(theme: AppTheme.light, home: const AllSetScreen()),
        ),
      );
      unmountOnTearDown(tester);
      await tester.pump();
    }

    CheerPose pose(WidgetTester tester) =>
        tester.widget<CheerGuide>(find.byType(CheerGuide)).pose;

    testWidgets('confetti plays once while she keeps jumping', (tester) async {
      useScreen(tester);
      await pumpScreen(tester);
      expect(find.byType(Confetti), findsOneWidget);

      await tester.pump(_ms(2900));
      expect(find.byType(Confetti), findsOneWidget);
      await tester.pump(_ms(200));
      await tester.pump();
      expect(find.byType(Confetti), findsNothing);

      final lifts = <double>{};
      for (var i = 0; i < 9; i++) {
        await tester.pump(_ms(100));
        lifts.add(pose(tester).lift);
      }
      expect(lifts.length, greaterThan(3));
      expect(find.byType(Confetti), findsNothing);
    });

    testWidgets('reduce motion: she stands still, with no confetti', (
      tester,
    ) async {
      useScreen(tester, reduceMotion: true);
      await pumpScreen(tester);

      expect(find.byType(Confetti), findsNothing);
      expect(pose(tester), same(CheerPose.still));
      await tester.pump(_ms(400));
      expect(pose(tester), same(CheerPose.still));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('pauses in the background and never replays the confetti', (
      tester,
    ) async {
      useScreen(tester);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await pumpScreen(tester);
      await tester.pump(_ms(2000));
      final before = pose(tester).lift;

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(seconds: 30));
      expect(tester.hasRunningAnimations, isFalse);
      expect(pose(tester).lift, before);
      expect(find.byType(Confetti), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(pose(tester).lift, before);
      // Only the last second is left.
      await tester.pump(_ms(1100));
      await tester.pump();
      expect(find.byType(Confetti), findsNothing);
    });

    testWidgets('screen readers get only the headline and the button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      useScreen(tester);
      await pumpScreen(tester);

      final labels = <String>[];
      void visit(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(tester.getSemantics(find.byType(Scaffold)));
      expect(labels, [_headline, 'Go to Home']);
      expect(
        tester.getSemantics(find.text(_headline)),
        isSemantics(label: _headline, isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('nothing moves while the keyboard closes', (tester) async {
      useScreen(tester);
      const bars = FakeViewPadding(top: 72, bottom: 72);
      tester.view
        ..viewPadding = bars
        ..padding = const FakeViewPadding(top: 72)
        ..viewInsets = const FakeViewPadding(bottom: 900);
      await pumpScreen(tester);
      (Rect, Rect) places() => (
        tester.getRect(find.byType(CheerGuide)),
        tester.getRect(find.byType(AppButton)),
      );
      final open = places();
      expect(open.$2.bottom, 780 - 24 - AppSpacing.lg);

      tester.view
        ..padding = bars
        ..viewInsets = FakeViewPadding.zero;
      await tester.pump();
      expect(places(), open);
      // The confetti starts from the real corners, behind the system bars.
      expect(
        tester.getRect(find.byType(Confetti)),
        const Rect.fromLTWH(0, 0, 360, 780),
      );
    });

    for (final (size, scale) in [
      (const Size(360, 780), 1.0),
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('${size.width.toInt()} x ${size.height.toInt()} at ${scale}x '
          'text: all of it fits, in order', (tester) async {
        useScreen(tester, size: size, scale: scale);
        await pumpScreen(tester);

        final guide = tester.getRect(find.byType(CheerGuide));
        final headline = tester.getRect(find.text(_headline));
        final button = tester.getRect(find.byType(AppButton));
        expect(guide.top, greaterThanOrEqualTo(0));
        expect(guide.left, greaterThanOrEqualTo(0));
        expect(guide.right, lessThanOrEqualTo(size.width));
        expect(guide.height, greaterThan(150));
        expect(headline.top, greaterThan(guide.bottom));
        expect(button.top, greaterThan(headline.bottom));
        expect(button.bottom, lessThanOrEqualTo(size.height));
        expect(
          tester.widget<Text>(find.text(_headline)).style,
          AppTextStyles.display,
        );
        if (size.height > 700) {
          expect(guide.height, AppCheerSize.guide + AppCheerSize.jumpRoom);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('after setup', () {
    late AppDatabase db;

    setUp(() {
      db = openTestDatabase();
      closeDatabaseOnTearDown(db);
    });

    Future<void> launch(WidgetTester tester, {FinishOnboarding? finish}) async {
      await tester.pumpWidget(
        ProviderScope(
          // A new key per launch, so every launch is a cold start.
          key: UniqueKey(),
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(_clock),
            if (finish != null)
              finishOnboardingProvider.overrideWithValue(finish),
          ],
          child: const TrakkiApp(),
        ),
      );
      unmountOnTearDown(tester);
      await settleDatabase(tester);
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pump();
      await tester.tap(find.text(text));
      await settleDatabase(tester);
    }

    /// Answers every step, up to "Start tracking".
    Future<void> toLastStep(WidgetTester tester) async {
      await tap(tester, 'Skip');
      for (var i = 0; i < 4; i++) {
        await tap(tester, 'Continue');
      }
      await tester.enterText(find.byType(TextField).at(1), '5000');
      await settleDatabase(tester);
    }

    bool celebrating(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(TrakkiApp)))
            .read(setupCelebrationProvider);

    testWidgets('it opens before Home, and the button goes Home for good', (
      tester,
    ) async {
      useScreen(tester);
      await launch(tester);
      await toLastStep(tester);

      await tester.tap(find.text('Start tracking'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(_ms(20));
        expect(find.byType(AppShell), findsNothing, reason: 'frame $i');
      }
      expect(find.byType(AllSetScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);

      // The confetti still flies, and the tap goes through it.
      expect(find.byType(Confetti), findsOneWidget);
      await tap(tester, 'Go to Home');
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(AllSetScreen), findsNothing);
      expect(celebrating(tester), isFalse);
    });

    testWidgets('system back goes Home, not back to setup', (tester) async {
      useScreen(tester);
      await launch(tester);
      await toLastStep(tester);
      await tap(tester, 'Start tracking');
      expect(find.byType(AllSetScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await settleDatabase(tester);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(AllSetScreen), findsNothing);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('closing the app on it opens Home next time', (tester) async {
      useScreen(tester);
      await launch(tester);
      await toLastStep(tester);
      await tap(tester, 'Start tracking');
      expect(find.byType(AllSetScreen), findsOneWidget);

      await launch(tester);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(AllSetScreen), findsNothing);
    });

    for (final throws in [true, false]) {
      testWidgets(
        throws
            ? 'a failed save never shows it'
            : 'setup that was already done never shows it',
        (tester) async {
          useScreen(tester);
          await launch(tester, finish: _NoSave(throws: throws));
          await toLastStep(tester);
          await tap(tester, 'Start tracking');

          expect(find.byType(AllSetScreen), findsNothing);
          expect(find.byType(OnboardingScreen), findsOneWidget);
          expect(celebrating(tester), isFalse);
        },
      );
    }

    for (final scale in [1.0, 2.0]) {
      testWidgets('at ${scale}x text, Go to Home is exactly where the last '
          "step's bottom button was", (tester) async {
        useScreen(tester, scale: scale);
        await launch(tester);
        await toLastStep(tester);
        final place = tester.getRect(
          find.widgetWithText(AppButton, "I'll add it later"),
        );
        await tap(tester, 'Start tracking');
        expect(
          tester.getRect(find.widgetWithText(AppButton, 'Go to Home')),
          place,
        );
      });
    }
  });
}
