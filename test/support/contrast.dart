import 'dart:ui' show Color;

/// The least contrast text may have with what is behind it (DESIGN.md
/// section 15).
const double minTextContrast = 4.5;

/// The WCAG contrast ratio of two solid colors, from 1 to 21.
double contrast(Color a, Color b) {
  final l = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (l.last + 0.05) / (l.first + 0.05);
}
