import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/plan_demo.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/speech_bubble.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide_images.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_guide_pose.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_playback.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_steps.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/track_demo.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/welcome_demo.dart';
import 'package:trakki/shared/widgets/cards/app_card.dart';

Duration _ms(int ms) => Duration(milliseconds: ms);

/// Room around the canvas, to see anything drawn outside it.
const double _margin = 40;
const Key _shot = Key('shot');

void main() {
  group('welcome pose', () {
    TourGuidePose at(int ms) => TourGuidePose.welcome(_ms(ms));

    test('bobs up 6 dp at 0.5, 1.5, and 2.5 s, then rests', () {
      for (final ms in [500, 1500, 2500]) {
        expect(at(ms).lift, closeTo(6, 0.001), reason: '$ms');
      }
      for (final ms in [0, 1000, 2000, 3000, 3500, 4900]) {
        expect(at(ms).lift, closeTo(0, 0.001), reason: '$ms');
      }
    });

    test('waves between -20 and +10 degrees, and rests from 3.5 s', () {
      const angles = {
        0: 0.0,
        500: -20.0,
        1000: 10.0,
        1500: -20.0,
        2000: 10.0,
        2500: -20.0,
        3000: 10.0,
        3500: 0.0,
        4200: 0.0,
      };
      angles.forEach((ms, degrees) {
        expect(at(ms).armDegrees, closeTo(degrees, 0.001), reason: '$ms');
      });
    });

    test('the mouth swaps every 0.3 s from 0.3 to 3 s, then smiles', () {
      expect(at(299).mouthOpen, isFalse);
      expect(at(300).mouthOpen, isTrue);
      expect(at(600).mouthOpen, isFalse);
      expect(at(900).mouthOpen, isTrue);
      expect(at(2999).mouthOpen, isTrue);
      expect(at(3000).mouthOpen, isFalse);
      expect(at(3400).mouthOpen, isFalse);
    });

    test('the bubble pops in and stays, and nothing replays', () {
      expect(at(0).bubble, 0);
      expect(at(250).bubble, 1);
      expect(at(3499).bubble, 1);
      expect(at(1000).happy, isFalse);
      // The same frame as with reduce motion, for good.
      for (final ms in [3500, 4999, 5500, 60000]) {
        expect(at(ms), same(TourGuidePose.welcomeStill), reason: '$ms');
      }
      expect(TourGuidePose.welcomeStill.bubble, 1);
    });
  });

  test('peek pose: rises once, bobs twice, then holds the edge, still', () {
    expect(TourPeekPose.at(Duration.zero).risen, 0);
    expect(TourPeekPose.at(_ms(690)).pawsOut, isFalse);
    expect(TourPeekPose.at(_ms(700)).pawsOut, isTrue);
    expect(TourPeekPose.at(_ms(1700)).lift, closeTo(3, 0.001));
    expect(TourPeekPose.at(_ms(2700)).lift, closeTo(0, 0.001));
    expect(TourPeekPose.at(_ms(3700)).lift, closeTo(3, 0.001));
    // No jump into the still frame, which she never leaves.
    expect(TourPeekPose.at(_ms(4699)).lift, closeTo(0, 0.001));
    for (final ms in [4700, 5700, 60000]) {
      expect(TourPeekPose.at(_ms(ms)), same(TourPeekPose.still), reason: '$ms');
    }
  });

  test('track pose: two hops and happy eyes after the deposit lands, then '
      'the wave ends', () {
    final landed = TrackDemo.depositLanded;
    TourGuidePose at(int afterMs) =>
        TourGuidePose.track(landed + _ms(afterMs), depositLanded: landed);

    expect(landed, _ms(2660));
    expect(at(-1).happy, isFalse);
    expect(at(-1).lift, 0);
    expect(at(0).happy, isTrue);
    expect(at(175).lift, closeTo(8, 0.001));
    expect(at(350).lift, closeTo(0, 0.001));
    expect(at(525).lift, closeTo(8, 0.001));
    expect(at(701).lift, 0);

    // She waves up to the end of the hops. From there the arm goes to rest
    // without a jump: less than 1 degree from one frame to the next.
    TourGuidePose after(int ms) =>
        TourGuidePose.track(_ms(ms), depositLanded: landed);
    expect(after(400).armDegrees, closeTo(-10, 0.001));
    expect(after(1200).armDegrees, closeTo(10, 0.001));
    for (var ms = 3360; ms < 4100; ms += 16) {
      expect(
        after(ms + 16).armDegrees,
        closeTo(after(ms).armDegrees, 1),
        reason: '$ms',
      );
    }
    for (final ms in [4000, 4400, 60000]) {
      expect(after(ms), same(TourGuidePose.trackStill), reason: '$ms');
    }
    expect(TourGuidePose.trackStill.happy, isTrue);
    expect(TourGuidePose.trackStill.armDegrees, 0);
  });

  testWidgets('playback: runs once to its end, and a rebuild never starts it '
      'again', (tester) async {
    late TourClock clock;
    Widget page({required bool active, bool dark = false}) => MediaQuery(
      data: MediaQueryData(
        platformBrightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: TourPlayback(
        active: active,
        end: _ms(4700),
        builder: (_, c) {
          clock = c;
          return const SizedBox.shrink();
        },
      ),
    );

    await tester.pumpWidget(page(active: true));
    await tester.pump(_ms(4000));
    expect(clock.elapsed.value, _ms(4000));
    expect(clock.step.value, TourSteps.full);
    expect(tester.binding.transientCallbackCount, 1);

    // A late frame still ends on exactly the finished frame.
    await tester.pump(_ms(900));
    expect(clock.elapsed.value, _ms(4700));
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(page(active: true, dark: true));
    await tester.pump(_ms(100));
    expect(clock.elapsed.value, _ms(4700));
    expect(tester.binding.transientCallbackCount, 0);

    // Leaving rewinds it, and coming back plays it once more.
    await tester.pumpWidget(page(active: false));
    expect(clock.elapsed.value, Duration.zero);
    await tester.pumpWidget(page(active: true));
    expect(tester.binding.transientCallbackCount, 1);
    await tester.pump(_ms(5000));
    expect(clock.elapsed.value, _ms(4700));
    expect(tester.binding.transientCallbackCount, 0);
  });

  group('drawn with the real font and pictures', () {
    setUpAll(() async {
      final loader = FontLoader(AppTextStyles.fontFamily);
      for (final weight in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        'ExtraBold',
      ]) {
        final bytes = File('assets/fonts/PlusJakartaSans-$weight.ttf')
            .readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    });

    TourClock clockAt(Duration elapsed, {bool isStill = false}) => TourClock(
      elapsed: ValueNotifier(elapsed),
      step: ValueNotifier(TourSteps.at(elapsed)),
      isStill: isStill,
    );

    Future<void> pumpDemo(WidgetTester tester, Widget demo) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 440);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: RepaintBoundary(
            key: _shot,
            child: Material(
              type: MaterialType.transparency,
              child: Center(
                child: SizedBox.fromSize(size: AppTourSize.canvas, child: demo),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final e in find.byType(TourGuidePicture).evaluate()) {
          await precacheImage((e.widget as TourGuidePicture).image, e);
        }
      });
      await tester.pump();
    }

    /// Every pixel outside the canvas is empty.
    Future<void> expectInsideCanvas(WidgetTester tester, String reason) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(_shot),
      );
      final bytes = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data;
      }))!;
      final canvas = const Offset(_margin, _margin) & AppTourSize.canvas;
      var outside = 0;
      var inside = 0;
      for (var y = 0; y < 440; y++) {
        for (var x = 0; x < 400; x++) {
          if (bytes.getUint8((y * 400 + x) * 4 + 3) == 0) continue;
          if (canvas.contains(Offset(x + 0.5, y + 0.5))) {
            inside++;
          } else {
            outside++;
          }
        }
      }
      expect(inside, greaterThan(1000), reason: '$reason: something is drawn');
      expect(outside, 0, reason: reason);
    }

    Widget demo(int page, TourClock clock) => switch (page) {
      0 => WelcomeDemo(clock: clock),
      1 => PlanDemo(clock: clock),
      _ => TrackDemo(clock: clock, today: DateTime.utc(2026, 9, 28)),
    };

    for (final page in [0, 1, 2]) {
      testWidgets('page ${page + 1} never draws outside the canvas', (
        tester,
      ) async {
        for (final ms in [
          100, 200, 350, 500, 1000, 1200, 1500, 1700, 2000, 2835, 3185, 4000, //
        ]) {
          await pumpDemo(tester, demo(page, clockAt(_ms(ms))));
          await expectInsideCanvas(tester, 'page ${page + 1} at $ms ms');
        }
        await pumpDemo(tester, demo(page, clockAt(_ms(3500), isStill: true)));
        await expectInsideCanvas(tester, 'page ${page + 1} still');
        expect(tester.takeException(), isNull);
        final folder = Platform.environment['TOUR_SHOTS'];
        if (folder != null) {
          await _save(tester, '$folder/page${page + 1}.png');
        }
      });
    }

    testWidgets('page 2 sits in the middle: about as much space above her as '
        'below the cards', (tester) async {
      await pumpDemo(tester, demo(1, clockAt(_ms(4000), isStill: true)));
      final canvas = const Offset(_margin, _margin) & AppTourSize.canvas;
      final above = AppTourSize.peekTop;
      final below =
          canvas.bottom - tester.getRect(find.byType(AppCard).last).bottom;
      expect(above, greaterThan(0));
      expect(below, greaterThan(0));
      expect(above, moreOrLessEquals(below, epsilon: AppSpacing.sm));
    });

    testWidgets('no text on pages 2 and 3 is cut off', (tester) async {
      for (final page in [1, 2]) {
        await pumpDemo(tester, demo(page, clockAt(_ms(4000))));
        final texts = tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        );
        expect(texts, isNotEmpty);
        for (final text in texts) {
          expect(
            text.didExceedMaxLines,
            isFalse,
            reason: text.text.toPlainText(),
          );
        }
      }
    });

    testWidgets('still frames: at rest, smiling, and happy on page 3', (
      tester,
    ) async {
      TourGuidePose pose() =>
          tester.widget<TourGuide>(find.byType(TourGuide)).pose;

      await pumpDemo(tester, demo(0, clockAt(_ms(500), isStill: true)));
      expect(pose().armDegrees, 0);
      expect(pose().mouthOpen, isFalse);
      expect(tester.widget<SpeechBubble>(find.byType(SpeechBubble)).scale, 1);

      await pumpDemo(tester, demo(2, clockAt(_ms(500), isStill: true)));
      expect(pose().armDegrees, 0);
      expect(pose().happy, isTrue);
    });
  });
}

/// Saves what is on screen, to look at by eye. Only when asked for.
Future<void> _save(WidgetTester tester, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}
