import 'package:material_ui/material_ui.dart';

/// Motion tokens (DESIGN.md section 13). Only progress bars, number changes,
/// sheets, the onboarding intro tour's illustrations, and the splash
/// ([AppSplashMotion]) animate.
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

/// The splash timeline (DESIGN.md section 10). Every time counts from the
/// first Flutter frame, which is blank like the native splash.
abstract final class AppSplashMotion {
  /// The standing pig hops up from below the screen, a little past its place,
  /// and settles.
  static const Duration pigInEnd = Duration(milliseconds: 350);
  static const Curve pigInCurve = peekCurve;

  /// The coin falls from off the screen and lands in the pig's arms.
  static const Duration coinStart = Duration(milliseconds: 500);

  /// The coin lands, and the pig turns happy.
  static const Duration coinLand = Duration(milliseconds: 950);
  static const Curve coinCurve = Curves.easeIn;

  static const Duration hopStart = Duration(milliseconds: 1050);
  static const Duration hopEnd = Duration(milliseconds: 1400);

  /// The standing pig shrinks and fades out.
  static const Duration pigOutStart = Duration(milliseconds: 1450);
  static const Duration pigOutEnd = Duration(milliseconds: 1700);

  /// The peeking pig rises from behind the word.
  static const Duration peekStart = Duration(milliseconds: 1650);
  static const Duration peekEnd = Duration(milliseconds: 2000);

  /// Goes about 3% past the end and settles. More would lift the paws
  /// visibly off the word.
  static const Curve peekCurve = Cubic(0.2, 0.9, 0.3, 1.12);

  /// The first letter starts here, each next one [letterStagger] later, so
  /// the sixth ends at 2.25 s.
  static const Duration lettersStart = Duration(milliseconds: 1650);
  static const Duration letterStagger = Duration(milliseconds: 60);
  static const Duration letterDuration = Duration(milliseconds: 300);
  static const Curve letterCurve = Curves.easeOutBack;

  /// The finished lockup holds for 1 s until here, then [fadeOut] runs.
  static const Duration total = Duration(milliseconds: 3250);
  static const Duration fadeOut = Duration(milliseconds: 200);

  /// How long the still lockup shows after onboarding (then [fadeOut] runs)
  /// and with reduce motion (then it is gone at once).
  static const Duration logoHold = Duration(milliseconds: 600);

  /// How long the native splash waits for the settings once the pictures are
  /// ready. After that the short logo plays.
  static const Duration maxSettingsWait = Duration(seconds: 1);
}
