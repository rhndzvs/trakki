import '../../../../../app/theme/app_motion.dart';
import '../../../../../core/money/money.dart';

/// Turns an illustration's progress into whole steps, so every amount it
/// shows comes from integer math and the finished frame is exact.
///
/// A step runs from 0 (start) to [full] (finished frame). Demos sequence
/// their parts with [window] and scale amounts with [money] and [scale].
abstract final class TourSteps {
  static const int full = 100;

  /// The step at [elapsed]: [full] after [AppTourMotion.play], where it
  /// stays. Whole microseconds in, a whole step out, so money never meets a
  /// double.
  static int at(Duration elapsed) =>
      (elapsed.inMicroseconds * full ~/ AppTourMotion.play.inMicroseconds)
          .clamp(0, full);

  /// The time at which [step] is reached.
  static Duration timeOf(int step) => AppTourMotion.play * step ~/ full;

  /// [step] mapped onto the part of the timeline from [from] to [to]
  /// (both steps): 0 before it, [full] after it, and in between counting
  /// up in whole steps.
  static int window(int step, int from, int to) {
    assert(from < to, 'a window needs from < to');
    if (step <= from) {
      return 0;
    }
    if (step >= to) {
      return full;
    }
    return (step - from) * full ~/ (to - from);
  }

  /// [amount] at [steps] of [full], rounded down to the centavo. Exactly
  /// [amount] at [full].
  static Money money(Money amount, int steps) =>
      Money(amount.minor * steps ~/ full);

  /// Any whole number (such as basis points) at [steps] of [full].
  static int scale(int value, int steps) => value * steps ~/ full;
}
