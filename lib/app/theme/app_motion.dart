import 'package:material_ui/material_ui.dart';

/// Motion tokens (DESIGN.md section 13). Only progress bars, number changes,
/// sheets, the start day on setup step 3, the onboarding intro tour
/// ([AppTourMotion]), the "You're all set!" screen ([AppCheerMotion]), and
/// the splash ([AppSplashMotion]) animate.
abstract final class AppMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOutCubic;

  /// [duration], or no animation when the user turned on reduce motion.
  static Duration durationFor(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// The intro tour's illustrations (DESIGN.md section 10). Every time counts
/// from the moment the page starts to play.
abstract final class AppTourMotion {
  /// The cards on pages 2 and 3 play once for this long, then hold.
  static const Duration play = Duration(milliseconds: 3500);

  /// One loop of the greeting on page 1.
  static const Duration cycle = Duration(milliseconds: 5000);

  /// She bobs, waves, and talks until here. Then the arm goes to rest.
  static const Duration greetEnd = Duration(milliseconds: 3000);

  /// One bob, highest in its middle (0.5 s, 1.5 s, and 2.5 s).
  static const Duration bobPeriod = Duration(milliseconds: 1000);

  /// From one end of a wave to the other, and the angles there.
  static const Duration armSwing = Duration(milliseconds: 500);
  static const double armUp = -20;
  static const double armDown = 10;

  /// The mouth opens here, then swaps every [talkSwap].
  static const Duration talkStart = Duration(milliseconds: 300);
  static const Duration talkSwap = Duration(milliseconds: 300);

  /// The bubble pops in at the start of the loop and out at its end.
  static const Duration bubblePop = Duration(milliseconds: 250);
  static const Curve bubbleCurve = Curves.easeOutBack;

  /// Page 2: she rises from behind the card once, then bobs.
  static const Duration riseStart = Duration(milliseconds: 200);
  static const Duration riseEnd = Duration(milliseconds: 700);
  static const Duration peekBobPeriod = Duration(milliseconds: 2000);

  /// Page 3: a small, endless wave, and [hops] hops after the deposit.
  static const Duration gentleWavePeriod = Duration(milliseconds: 1600);
  static const double gentleWaveDegrees = 10;
  static const Duration hop = Duration(milliseconds: 350);
  static const int hops = 2;
}

/// The "You're all set!" screen (DESIGN.md section 10).
abstract final class AppCheerMotion {
  /// One jump. It loops while the screen is open.
  static const Duration cycle = Duration(milliseconds: 900);

  /// The moments of a jump, as shares of [cycle].
  static const double crouch = 0.12;
  static const double top = 0.40;
  static const double land = 0.68;
  static const double rebound = 0.82;

  /// The left arm's angles on the ground and at the top of the jump.
  static const double armDown = -8;
  static const double armUp = 16;

  /// The shadow's width and opacity at the top of the jump.
  static const double shadowAtTop = 0.6;

  /// The confetti plays once. The last piece leaves its corner by
  /// [confettiLastStart], pieces climb between the two rise times, and they
  /// disappear between [confettiFirstEnd] and [confettiEnd].
  static const Duration confettiLastStart = Duration(milliseconds: 250);
  static const Duration confettiMinRise = Duration(milliseconds: 600);
  static const Duration confettiMaxRise = Duration(milliseconds: 1000);
  static const Duration confettiFirstEnd = Duration(milliseconds: 2400);
  static const Duration confettiEnd = Duration(milliseconds: 3000);
  static const Duration confettiFade = Duration(milliseconds: 800);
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
