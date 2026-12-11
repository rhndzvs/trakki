/// 8-pt spacing grid and shape radii from DESIGN.md.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double screenPadding = 16;
  static const double cardPadding = 16;

  static const double cardRadius = 20;

  /// Material elevation of a card: just enough for a soft shadow.
  static const double cardElevation = 1;
  static const double inputRadius = 12;
  static const double minTapTarget = 48;

  /// Widest the content column gets on tablets and desktop browsers.
  static const double maxContentWidth = 600;

  /// Fully rounded ends for pills.
  static const double pillRadius = 999;
}
