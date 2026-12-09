import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum BadgeTone { success, warning, error, neutral }

/// Pill with an icon and text. Color never carries meaning alone.
///
/// The text stays dark for contrast: the orange and green status colors are
/// below WCAG AA for small text on a light background, so they tint the pill
/// and color the icon only.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.tone, required this.label});

  final BadgeTone tone;
  final String label;

  (Color, IconData) get _style => switch (tone) {
    BadgeTone.success => (AppColors.success, Icons.check_circle),
    BadgeTone.warning => (AppColors.warning, Icons.warning_amber_rounded),
    BadgeTone.error => (AppColors.error, Icons.error),
    BadgeTone.neutral => (AppColors.mutedText, Icons.info_outline),
  };

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _style;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
