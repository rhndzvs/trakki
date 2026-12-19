import 'package:material_ui/material_ui.dart';

/// Motion tokens (DESIGN.md section 13). Only progress bars, number changes,
/// sheets, and the onboarding intro tour's illustrations animate.
abstract final class AppMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOutCubic;

  /// One loop of an intro tour illustration: it plays for the first 70%
  /// (3.5 s), then holds the finished frame (1.5 s) before it replays.
  static const Duration illustrationCycle = Duration(milliseconds: 5000);

  /// [duration], or no animation when the user turned on reduce motion.
  static Duration durationFor(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
