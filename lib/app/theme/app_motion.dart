import 'package:material_ui/material_ui.dart';

/// Motion tokens (DESIGN.md section 13). Only progress bars, number changes,
/// and sheets animate.
abstract final class AppMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOutCubic;

  /// [duration], or no animation when the user turned on reduce motion.
  static Duration durationFor(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
