import 'package:material_ui/material_ui.dart';

/// Color tokens from DESIGN.md. Use these instead of raw hex values.
abstract final class AppColors {
  /// Brand pink. White text on it is 6.04:1.
  static const primary = Color(0xFFBE185D);

  /// Light pink for hero cards and selected states. On it, use [text],
  /// [mutedOnTint] or [primary], never [mutedText].
  static const primaryTint = Color(0xFFFDF2F8);

  /// The page. Cards are flat white on it; the tonal step (1.10:1) is what
  /// separates them. Text directly on it uses [text], [mutedOnTint] or
  /// [primary], never [mutedText] (4.34:1).
  static const background = Color(0xFFF1F5F9);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF0F172A);
  static const mutedText = Color(0xFF64748B);
  static const outline = Color(0xFFCBD5E1);

  /// Calculated fields. One step darker than [background], so a calculated
  /// field still reads as a filled box on the page as well as on a card.
  static const calculatedTint = Color(0xFFE2E8F0);

  /// Muted text on the page background, the calculated tint or the primary
  /// tint. [mutedText] is under WCAG AA on all three; this darker slate keeps
  /// the same feel at 6.15:1 or more.
  static const mutedOnTint = Color(0xFF475569);

  // Default category colors, taken from `CategoryPalette` (a test keeps them
  // in sync). Fixed everywhere: charts, badges, progress bars.
  static const commute = Color(0xFF0284C7);
  static const savings = Color(0xFF059669);
  static const wants = Color(0xFFA16207);
  static const familySupport = Color(0xFF7C3AED); // violet

  // Status colors. Always pair with an icon and a text label.
  static const success = Color(0xFF059669);
  static const warning = Color(0xFFEA580C);
  static const error = Color(0xFFC81E1E);
}
