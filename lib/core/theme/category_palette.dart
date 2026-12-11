import 'package:material_ui/material_ui.dart';

/// The eight category colors from DESIGN.md, in table order. A category
/// stores the token ([name]), never the hex, so the palette can change
/// without touching stored data.
///
/// Pink (brand), red and orange (error and warning) are left out on purpose.
enum CategoryPalette {
  sky(Color(0xFF0284C7)),
  emerald(Color(0xFF059669)),
  amber(Color(0xFFA16207)),
  violet(Color(0xFF7C3AED)),
  teal(Color(0xFF0F766E)),
  lime(Color(0xFF4D7C0F)),
  slate(Color(0xFF475569)),
  brown(Color(0xFF92400E));

  const CategoryPalette(this.color);

  final Color color;
}
