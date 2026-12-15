import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';

/// Every icon in the app goes through this, so size and color stay
/// consistent. Pass an icon from `AppIcons` (Phosphor glyphs).
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = AppIconSize.standard,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;

  /// One of the [AppIconSize] tokens.
  final double size;

  /// Leave null to use the theme's icon color for the context.
  final Color? color;

  /// Set only when the icon means something on its own. Decorative icons
  /// next to text stay silent.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
}
