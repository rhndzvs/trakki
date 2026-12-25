import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';
import 'app_card.dart';

/// One option in a pick-one list, such as a template or a pay model.
///
/// Selected shows a tinted fill plus a filled check icon, so the state never
/// relies on color alone. Screen readers hear it as a selected option.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    required this.title,
    required this.selected,
    required this.onTap,
    super.key,
    this.description,
    this.descriptionSemanticsLabel,
    this.icon,
    this.leading,
    this.footer,
  }) : assert(icon == null || leading == null, 'Pass an icon or a leading');

  final String title;
  final String? description;

  /// What screen readers say instead of [description], when it differs.
  final String? descriptionSemanticsLabel;
  final IconData? icon;

  /// Shown on the left when it is not an [icon], such as a flag.
  final Widget? leading;

  /// Shown under the texts and as wide as they can get, such as a small bar.
  final Widget? footer;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glyph = icon;
    final start = glyph == null
        ? leading
        : AppIcon(glyph, color: AppColors.primary);
    final subtitle = description;
    final below = footer;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: AppCard(
          onTap: onTap,
          selected: selected,
          child: Row(
            children: [
              if (start != null) ...[
                start,
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // No line limit: the user needs the whole text to
                    // choose, also at large text on a small phone.
                    Text(title, style: AppTextStyles.bodyStrong),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall,
                        semanticsLabel: descriptionSemanticsLabel,
                      ),
                    if (below != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      below,
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              AppIcon(
                selected ? AppIcons.checkCircleFill : AppIcons.circle,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
