import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_motion.dart';
import '../../../../../app/theme/app_spacing.dart';

/// How the celebrating mascot looks at one moment of her jump.
@immutable
class CheerPose {
  const CheerPose({
    this.lift = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.armDegrees = 0,
    this.shadow = 1,
  });

  /// Loops every [AppCheerMotion.cycle].
  factory CheerPose.at(Duration elapsed) {
    final cycle = AppCheerMotion.cycle.inMicroseconds;
    final t = (elapsed.inMicroseconds % cycle) / cycle;
    return CheerPose(
      lift: _value(t, _lift),
      scaleX: _value(t, _scaleX),
      scaleY: _value(t, _scaleY),
      armDegrees: _value(t, _arm),
      shadow: _value(t, _shadow),
    );
  }

  /// Standing (reduce motion).
  static const CheerPose still = CheerPose();

  /// How far she is above the ground, in dp. Her shadow stays put.
  final double lift;

  final double scaleX;
  final double scaleY;

  /// The left arm's turn; the right one mirrors it. Positive raises both.
  final double armDegrees;

  /// The shadow's width and opacity, as a share of the full ones.
  final double shadow;

  // Each entry: the share of the loop, the value there, and the curve that
  // leads to it from the entry before.
  static const _lift = [
    (AppCheerMotion.crouch, 0.0, Curves.linear),
    // Slows down toward the top and speeds up on the way down.
    (AppCheerMotion.top, AppCheerSize.jump, Curves.easeOut),
    (AppCheerMotion.land, 0.0, Curves.easeIn),
  ];
  static const _scaleX = [
    (0.0, 1.0, Curves.linear),
    (AppCheerMotion.crouch, 1.08, Curves.easeInOut),
    (AppCheerMotion.top, 0.95, Curves.easeInOut),
    (AppCheerMotion.land, 1.09, Curves.easeInOut),
    (AppCheerMotion.rebound, 0.98, Curves.easeInOut),
    (1.0, 1.0, Curves.easeInOut),
  ];
  static const _scaleY = [
    (0.0, 1.0, Curves.linear),
    (AppCheerMotion.crouch, 0.90, Curves.easeInOut),
    (AppCheerMotion.top, 1.06, Curves.easeInOut),
    (AppCheerMotion.land, 0.89, Curves.easeInOut),
    (AppCheerMotion.rebound, 1.02, Curves.easeInOut),
    (1.0, 1.0, Curves.easeInOut),
  ];
  static const _arm = [
    (0.0, AppCheerMotion.armDown, Curves.linear),
    (AppCheerMotion.top, AppCheerMotion.armUp, Curves.easeInOut),
    (1.0, AppCheerMotion.armDown, Curves.easeInOut),
  ];
  static const _shadow = [
    (0.0, 1.0, Curves.linear),
    (AppCheerMotion.top, AppCheerMotion.shadowAtTop, Curves.easeInOut),
    (AppCheerMotion.land, 1.0, Curves.easeInOut),
  ];

  static double _value(double t, List<(double, double, Curve)> frames) {
    if (t <= frames.first.$1) return frames.first.$2;
    for (var i = 1; i < frames.length; i++) {
      final (at, value, curve) = frames[i];
      if (t <= at) {
        final (from, start, _) = frames[i - 1];
        return start +
            (value - start) * curve.transform((t - from) / (at - from));
      }
    }
    return frames.last.$2;
  }
}
