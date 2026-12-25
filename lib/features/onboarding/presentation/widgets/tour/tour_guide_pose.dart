import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_motion.dart';
import '../../../../../app/theme/app_spacing.dart';

/// How the standing mascot looks at one moment. Worked out from the time
/// since the page started playing; no money ever comes near these doubles.
@immutable
class TourGuidePose {
  const TourGuidePose({
    this.lift = 0,
    this.armDegrees = 0,
    this.mouthOpen = false,
    this.happy = false,
    this.bubble = 1,
  });

  /// Page 1: bobs, waves, and talks once, then stands still.
  factory TourGuidePose.welcome(Duration t) {
    if (t >= AppTourMotion.greetRest) return welcomeStill;
    final sinceTalk = t - AppTourMotion.talkStart;
    return TourGuidePose(
      lift: t < AppTourMotion.greetEnd
          ? AppTourSize.bob * _wave(t, AppTourMotion.bobPeriod)
          : 0,
      armDegrees: _greetingArm(t),
      mouthOpen:
          !sinceTalk.isNegative &&
          t < AppTourMotion.greetEnd &&
          (sinceTalk.inMicroseconds ~/ AppTourMotion.talkSwap.inMicroseconds)
              .isEven,
      bubble: _bubble(t),
    );
  }

  /// Page 3: waves gently. From [depositLanded] on she has happy eyes, and
  /// she hops twice. After the hops the wave gets smaller until she is still.
  factory TourGuidePose.track(
    Duration elapsed, {
    required Duration depositLanded,
  }) {
    const waveEnd = AppTourMotion.gentleWaveEnd;
    if (elapsed >= waveEnd) return trackStill;
    final since = elapsed - depositLanded;
    final happy = !since.isNegative;
    final hops = _share(since, AppTourMotion.hop);
    final hopsEnd = depositLanded + AppTourMotion.hop * AppTourMotion.hops;
    // Full size until the hops are done, then down to nothing.
    final waveSize = _share(
      waveEnd - elapsed,
      waveEnd - hopsEnd,
    ).clamp(0.0, 1.0);
    return TourGuidePose(
      lift: happy && hops < AppTourMotion.hops
          ? AppTourSize.hop * math.sin(math.pi * hops).abs()
          : 0,
      armDegrees:
          -AppTourMotion.gentleWaveDegrees *
          waveSize *
          math.sin(
            2 * math.pi * _share(elapsed, AppTourMotion.gentleWavePeriod),
          ),
      happy: happy,
    );
  }

  /// The finished frame of page 1, also the still one with reduce motion.
  static const TourGuidePose welcomeStill = TourGuidePose();

  /// The finished frame of page 3, also the still one with reduce motion.
  static const TourGuidePose trackStill = TourGuidePose(happy: true);

  /// How far she is above her place, in dp. Her shadow stays put.
  final double lift;

  /// The waving arm's turn. Negative raises the hand.
  final double armDegrees;

  final bool mouthOpen;
  final bool happy;

  /// The speech bubble's scale: 0 is hidden, 1 is full size.
  final double bubble;

  static double _share(Duration part, Duration whole) =>
      part.inMicroseconds / whole.inMicroseconds;

  /// 0 at the start of each [period], 1 in its middle, and 0 again.
  static double _wave(Duration t, Duration period) =>
      (1 - math.cos(2 * math.pi * _share(t, period))) / 2;

  /// Up at 0.5 s, down at 1 s, and so on, then back to rest.
  static double _greetingArm(Duration t) {
    const swing = AppTourMotion.armSwing;
    const end = AppTourMotion.greetEnd;
    double at(int swings) {
      if (swings == 0 || swing * swings > end) return 0;
      return swings.isOdd ? AppTourMotion.armUp : AppTourMotion.armDown;
    }

    final swings = t.inMicroseconds ~/ swing.inMicroseconds;
    final eased = Curves.easeInOut.transform(_share(t - swing * swings, swing));
    return at(swings) + (at(swings + 1) - at(swings)) * eased;
  }

  static double _bubble(Duration t) {
    const pop = AppTourMotion.bubblePop;
    return t < pop ? AppTourMotion.bubbleCurve.transform(_share(t, pop)) : 1;
  }
}

/// Where the peeking mascot of page 2 is at one moment.
@immutable
class TourPeekPose {
  const TourPeekPose({this.risen = 1, this.lift = 0, this.pawsOut = true});

  /// Rises once from behind the card, bobs twice, then stays still.
  factory TourPeekPose.at(Duration elapsed) {
    if (elapsed >= AppTourMotion.peekEnd) return still;
    final sinceRisen = elapsed - AppTourMotion.riseEnd;
    if (!sinceRisen.isNegative) {
      return TourPeekPose(
        lift:
            AppTourSize.peekBob *
            TourGuidePose._wave(sinceRisen, AppTourMotion.peekBobPeriod),
      );
    }
    const start = AppTourMotion.riseStart;
    final share = TourGuidePose._share(
      elapsed - start,
      AppTourMotion.riseEnd - start,
    ).clamp(0.0, 1.0);
    return TourPeekPose(
      risen: AppMotion.curve.transform(share),
      pawsOut: false,
    );
  }

  /// The finished frame, also the still one with reduce motion.
  static const TourPeekPose still = TourPeekPose();

  /// 0 fully behind the card, 1 in her place.
  final double risen;

  /// How far she is above her place, in dp.
  final double lift;

  /// Whether her paws hold the card's edge, in front of it.
  final bool pawsOut;
}
