import 'package:material_ui/material_ui.dart';

/// Motion from DESIGN.md: short, ease-out, and none at all when the system
/// "reduce motion" setting is on.
abstract final class AppMotion {
  static const short = Duration(milliseconds: 200);

  /// Setup step changes: the horizontal slide and the progress bar fill.
  static const step = Duration(milliseconds: 250);

  /// For the one soft animation that celebrates a good moment.
  static const celebrate = Duration(milliseconds: 400);

  static const curve = Curves.easeOut;

  /// [duration], or zero when the user asked for reduced motion.
  static Duration of(BuildContext context, [Duration duration = short]) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
