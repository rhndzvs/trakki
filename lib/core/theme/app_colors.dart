import 'package:material_ui/material_ui.dart';

/// Color tokens from DESIGN.md. Use these instead of raw hex values.
abstract final class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF0F172A);
  static const mutedText = Color(0xFF64748B);
  static const outline = Color(0xFFCBD5E1);
  static const calculatedTint = Color(0xFFF1F5F9);

  /// Muted text on the calculated tint. [mutedText] is 4.34:1 there, just
  /// under WCAG AA; this darker slate keeps the same feel at 7:1.
  static const mutedOnTint = Color(0xFF475569);

  // Category colors, fixed everywhere (charts, badges, progress bars).
  static const commute = Color(0xFF0284C7);
  static const savings = Color(0xFF059669);
  static const wants = Color(0xFFD97706);
  static const familySupport = Color(0xFFDB2777);

  // Status colors. Always pair with an icon and a text label.
  static const success = Color(0xFF059669);
  static const warning = Color(0xFFEA580C);
  static const error = Color(0xFFDC2626);
}
