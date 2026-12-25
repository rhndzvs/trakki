import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// One choice in a row of pill chips, such as a filter or a category to
/// pick. Unselected chips are white with a thin outline, like cards; the
/// selected one fills with `primary`, with white text and a check, so the
/// choice never depends on color alone. At least 48 dp tall.
///
/// [leading] is an optional icon before the label, such as a category
/// icon. It is swapped for the check while selected.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.leading,
  });

  final String label;
  final bool selected;

  /// Null disables the chip.
  final VoidCallback? onSelected;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final enabled = onSelected != null;
    final color = !enabled
        ? AppColors.textDisabled
        : selected
        ? AppColors.onPrimary
        : AppColors.textPrimary;
    final fill = !selected
        ? AppElevation.level1
        : enabled
        ? AppColors.primary
        : AppElevation.level2;
    final overlay = selected
        ? AppElevation.pressedOverlayOnPrimary
        : AppElevation.pressedOverlay;
    final icon = leading;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.fullAll,
            side: selected
                ? BorderSide.none
                : const BorderSide(
                    color: AppColors.outline,
                    width: AppStroke.hairline,
                  ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSelected,
            splashColor: overlay,
            highlightColor: overlay,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected)
                    AppIcon(
                      AppIcons.checkCircleFill,
                      size: AppIconSize.inline,
                      color: color,
                    )
                  else
                    ?icon,
                  if (selected || icon != null)
                    const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      label,
                      style: AppTextStyles.bodyStrong.copyWith(color: color),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: AppTextStyles.labelHeightBehavior,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
