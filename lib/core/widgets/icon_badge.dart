import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// An icon on a soft tint of its own color, for card headers and list rows.
/// Decorative: the text next to it says what it is.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        ),
        child: Icon(icon, size: 24, color: color),
      ),
    );
  }
}
