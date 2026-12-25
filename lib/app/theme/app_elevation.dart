/// Surface levels (DESIGN.md section 5): cards with a thin outline on the
/// screen background, and another grey for anything inside a card. No shadows
/// anywhere. `AppPalette.surfaceOf` gives each level its color.
enum AppSurfaceLevel {
  /// Screen background.
  zero,

  /// Cards and list groups.
  one,

  /// Anything inside a card. Nothing goes deeper than this.
  two,
}

abstract final class AppElevation {
  /// The strength of the pressed overlays in `AppPalette`.
  static const double pressedOverlayOpacity = 0.08;

  /// The strength of `AppPalette.dividerOnPrimary`.
  static const double dividerOnPrimaryOpacity = 0.3;
}
