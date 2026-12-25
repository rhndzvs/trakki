import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_motion.dart';
import '../../../../../app/theme/app_spacing.dart';

/// Where one piece is at one moment.
typedef ConfettiMoment = ({
  /// Shares of the area: (0, 0) is the top left, (1, 1) the bottom right.
  Offset place,
  double angle,

  /// How much of its height shows, -1 to 1, as it tumbles.
  double tumble,
  double opacity,
});

/// One piece of confetti. It shoots from a bottom corner to its [peak], then
/// falls, spins, and fades.
@immutable
class ConfettiPiece {
  const ConfettiPiece({
    required this.fromLeft,
    required this.peak,
    required this.start,
    required this.rise,
    required this.end,
    required this.fall,
    required this.drift,
    required this.spin,
    required this.isDot,
    required this.color,
  });

  final bool fromLeft;
  final Offset peak;

  /// When it leaves its corner, how long it climbs, and when it is gone.
  final Duration start;
  final Duration rise;
  final Duration end;

  /// How far it falls and drifts sideways after the peak.
  final double fall;
  final double drift;

  /// Radians per second.
  final double spin;
  final bool isDot;
  final Color color;

  /// Half from each corner. Always the same pieces: the seed is fixed.
  static List<ConfettiPiece> burst() {
    final random = math.Random(7);
    double between(double low, double high) =>
        low + (high - low) * random.nextDouble();
    Duration time(Duration low, Duration high) =>
        low + (high - low) * random.nextDouble();

    const perSide = AppCheerSize.confettiCount ~/ 2;
    return [
      for (var i = 0; i < perSide; i++)
        for (final fromLeft in [true, false])
          () {
            final across = between(0.04, 0.62);
            return ConfettiPiece(
              fromLeft: fromLeft,
              peak: Offset(
                fromLeft ? across : 1 - across,
                // One height band per piece, so there are no empty patches.
                AppCheerSize.confettiArea * (i + random.nextDouble()) / perSide,
              ),
              start: time(Duration.zero, AppCheerMotion.confettiLastStart),
              rise: time(
                AppCheerMotion.confettiMinRise,
                AppCheerMotion.confettiMaxRise,
              ),
              end: time(
                AppCheerMotion.confettiFirstEnd,
                AppCheerMotion.confettiEnd,
              ),
              fall: between(0.25, 0.5),
              drift: between(-0.08, 0.08),
              spin: between(3, 9) * (random.nextBool() ? 1 : -1),
              isDot: i % 3 == 0,
              color:
                  ConfettiColors.all[random.nextInt(ConfettiColors.all.length)],
            );
          }(),
    ];
  }

  /// Null before it starts and once it is gone.
  ConfettiMoment? at(Duration elapsed) {
    if (elapsed < start || elapsed >= end) return null;
    final since = elapsed - start;
    final up = Curves.easeOutCubic.transform(math.min(1, since / rise));
    final down = math.max(0.0, (since - rise) / (end - start - rise));
    final corner = Offset(fromLeft ? 0 : 1, 1);
    final angle = spin * since.inMicroseconds / Duration.microsecondsPerSecond;
    return (
      place:
          Offset.lerp(corner, peak, up)! +
          Offset(drift * down, fall * down * down),
      angle: angle,
      tumble: math.cos(angle * 1.7),
      opacity: math.min(1, (end - elapsed) / AppCheerMotion.confettiFade),
    );
  }
}

extension on Duration {
  double operator /(Duration other) => inMicroseconds / other.inMicroseconds;
}

/// The confetti, filling the box it gets. Decorative: taps pass through and
/// screen readers skip it.
class Confetti extends StatefulWidget {
  const Confetti({required this.elapsed, super.key});

  final ValueListenable<Duration> elapsed;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> {
  final List<ConfettiPiece> _pieces = ConfettiPiece.burst();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ConfettiPainter(_pieces, widget.elapsed),
          size: Size.infinite,
          willChange: true,
        ),
      ),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.elapsed) : super(repaint: elapsed);

  final List<ConfettiPiece> pieces;
  final ValueListenable<Duration> elapsed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final piece in pieces) {
      final now = piece.at(elapsed.value);
      if (now == null) continue;
      paint.color = piece.color.withValues(alpha: now.opacity);
      final center = now.place.scale(size.width, size.height);
      if (piece.isDot) {
        canvas.drawCircle(center, AppCheerSize.confettiDot / 2, paint);
        continue;
      }
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(now.angle)
        ..scale(1, now.tumble)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: AppCheerSize.confettiPiece.width,
            height: AppCheerSize.confettiPiece.height,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.elapsed != elapsed || oldDelegate.pieces != pieces;
}
