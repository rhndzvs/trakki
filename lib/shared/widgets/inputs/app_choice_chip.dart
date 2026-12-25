import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';

/// One choice in a row of pill chips, such as a filter or a category to
/// pick. Unselected chips are `surface1` with a thin outline, like cards; the
/// selected one is solid `primary` with white text, and is announced as
/// selected. It has no check mark: the one place where a choice shows by
/// color alone (DESIGN.md section 15). At least 48 dp tall.
///
/// [icon] is an optional icon before the label, such as a category icon, in
/// [iconColor]. It turns white while selected, so it stays readable on pink.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool selected;

  /// Null disables the chip.
  final VoidCallback? onSelected;
  final IconData? icon;

  /// Leave null to use the label's color.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onSelected != null;
    final color = !enabled
        ? colors.textDisabled
        : selected
        ? colors.onPrimary
        : colors.textPrimary;
    final fill = !selected
        ? colors.surface1
        : enabled
        ? colors.primary
        : colors.surface2;
    final overlay = selected
        ? colors.pressedOverlayOnPrimary
        : colors.pressedOverlay;
    final icon = this.icon;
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
                : BorderSide(color: colors.outline, width: AppStroke.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSelected,
            splashColor: overlay,
            highlightColor: overlay,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.chipPadding,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    AppIcon(
                      icon,
                      size: AppIconSize.inline,
                      color: selected ? color : iconColor ?? color,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: colors.textStyles.bodyStrong.copyWith(
                        color: color,
                      ),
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
