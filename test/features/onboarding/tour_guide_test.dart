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

    test('the bubble pops in and out, and the loop replays', () {
      expect(at(0).bubble, 0);
      expect(at(250).bubble, 1);
      expect(at(4700).bubble, 1);
      expect(at(4999).bubble, lessThan(0.01));
      expect(at(5500).lift, at(500).lift);
      expect(at(5500).armDegrees, at(500).armDegrees);
      expect(at(1000).happy, isFalse);
    });
  });

  test('peek pose: rises once, then bobs with her paws on the edge', () {
    expect(TourPeekPose.at(Duration.zero).risen, 0);
    expect(TourPeekPose.at(_ms(690)).pawsOut, isFalse);
    expect(TourPeekPose.at(_ms(700)).pawsOut, isTrue);
    expect(TourPeekPose.at(_ms(1700)).lift, closeTo(3, 0.001));
    expect(TourPeekPose.at(_ms(2700)).lift, closeTo(0, 0.001));
    // Never goes back behind the card.
    expect(TourPeekPose.at(const Duration(minutes: 1)).risen, 1);
  });

  test('track pose: two hops and happy eyes after the deposit lands', () {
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
    expect(at(60000).happy, isTrue);
    // Still waving a minute later.
    expect(
      {for (var i = 0; i < 8; i++) at(60000 + i * 200).armDegrees}.length,
      greaterThan(3),
    );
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
