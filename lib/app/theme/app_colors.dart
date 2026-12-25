import 'package:material_ui/material_ui.dart';

import '../../domain/models/category_style_keys.dart';

/// The light theme's hex values (DESIGN.md section 2). Widgets never use this
/// class: they read `context.colors` (`AppPalette`), which follows the phone.
///
/// [primary], [onPrimary], [balanceDeep], and [balanceLight] are the same in
/// both themes.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFC93B73);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primarySoft = Color(0xFFF8B4CB);
  static const Color primaryContainer = Color(0xFFFCE4EC);
  static const Color onPrimaryContainer = Color(0xFF7A1F45);

  // The two ends of the Balance card's gradient (AppGradients). White text
  // is not readable on [balanceLight], so nothing may sit on it.
  static const Color balanceDeep = Color(0xFFA92D63);
  static const Color balanceLight = Color(0xFFEC79A5);

  // Surfaces
  static const Color surface0 = Color(0xFFF7F7F8);
  static const Color surface1 = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFEDEDF0);
  static const Color surfaceInput = Color(0xFFFFFFFF);

  /// The thin line around cards and unselected chips.
  static const Color outline = Color(0xFFECECEF);

  /// `#141416` at 40% opacity (0x66 = 102 / 255).
  static const Color scrim = Color(0x66141416);

  // Text
  static const Color textPrimary = Color(0xFF141416);
  static const Color textSecondary = Color(0xFF66666E);
  static const Color textDisabled = Color(0xFF9A9AA2);

  /// Placeholders: readable, but clearly not typed text.
  static const Color textHint = Color(0xFF73737B);

  // Status
  static const Color success = Color(0xFF24744F);
  static const Color warning = Color(0xFFB7791F);
  static const Color danger = Color(0xFFD9402B);
  static const Color successContainer = Color(0xFFDFF3E9);
  static const Color warningContainer = Color(0xFFFBEFD5);
  static const Color dangerContainer = Color(0xFFFBE0DB);
}

/// The dark theme's hex values, "Charcoal" (DESIGN.md section 2.6). Read
/// through `context.colors`, like [AppColors].
abstract final class AppDarkColors {
  // Brand
  static const Color accent = Color(0xFFF07FA8);
  static const Color primarySoft = Color(0xFF8A4A63);
  static const Color primaryContainer = Color(0xFF3D1B2A);
  static const Color onPrimaryContainer = Color(0xFFF8B4CB);

  // Surfaces
  static const Color surface0 = Color(0xFF111113);
  static const Color surface1 = Color(0xFF1B1B1E);
  static const Color surface2 = Color(0xFF2A2A2F);
  static const Color surfaceInput = Color(0xFF1B1B1E);
  static const Color outline = Color(0xFF2C2C31);

  /// Black at 60% opacity (0x99 = 153 / 255).
  static const Color scrim = Color(0x99000000);

  // Text
  static const Color textPrimary = Color(0xFFF2F2F4);
  static const Color textSecondary = Color(0xFFA6A6AE);
  static const Color textDisabled = Color(0xFF6A6A72);
  static const Color textHint = Color(0xFF888890);

  // Status
  static const Color success = Color(0xFF5CC493);
  static const Color warning = Color(0xFFE5A84B);
  static const Color danger = Color(0xFFF2705C);
  static const Color successContainer = Color(0xFF15321F);
  static const Color warningContainer = Color(0xFF35280F);
  static const Color dangerContainer = Color(0xFF3A1C18);

  /// The one category color that differs: the light theme's plum is only
  /// 1.9:1 on a dark icon circle.
  static const Color plum = Color(0xFFA8609A);

  static const Map<String, Color> categoryByKey = {
    CategoryColorKeys.pink: CategoryColors.pink,
    CategoryColorKeys.peach: CategoryColors.peach,
    CategoryColorKeys.plum: plum,
    CategoryColorKeys.lilac: CategoryColors.lilac,
    CategoryColorKeys.teal: CategoryColors.teal,
    CategoryColorKeys.gold: CategoryColors.gold,
    CategoryColorKeys.sky: CategoryColors.sky,
    CategoryColorKeys.sage: CategoryColors.sage,
  };
}

/// The fixed category palette (DESIGN.md section 2.5). Categories store the
/// key, not the color, so the palette can change without a migration. Widgets
/// use `context.colors.category(key)`.
abstract final class CategoryColors {
  static const Color pink = Color(0xFFE0558A);
  static const Color peach = Color(0xFFF4A582);
  static const Color plum = Color(0xFF7B3F6E);
  static const Color lilac = Color(0xFFA98BD6);
  static const Color teal = Color(0xFF3DA5A0);
  static const Color gold = Color(0xFFE8B04A);
  static const Color sky = Color(0xFF5B9BD5);
  static const Color sage = Color(0xFF8DB580);

  static const Map<String, Color> byKey = {
    CategoryColorKeys.pink: pink,
    CategoryColorKeys.peach: peach,
    CategoryColorKeys.plum: plum,
    CategoryColorKeys.lilac: lilac,
    CategoryColorKeys.teal: teal,
    CategoryColorKeys.gold: gold,
    CategoryColorKeys.sky: sky,
    CategoryColorKeys.sage: sage,
  };
}

/// The confetti on the "You're all set!" screen (DESIGN.md section 2.5):
/// mostly pinks, with a gold, a green, and a blue. Decoration only, and
/// equally bright in both themes, so widgets may use it directly.
abstract final class ConfettiColors {
  static const List<Color> all = [
    AppColors.primary,
    AppColors.primarySoft,
    CategoryColors.pink,
    CategoryColors.gold,
    CategoryColors.sage,
    CategoryColors.sky,
  ];
}
