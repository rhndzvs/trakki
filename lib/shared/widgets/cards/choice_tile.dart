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
    this.icon,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final leading = icon;
    final subtitle = description;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: AppCard(
          onTap: onTap,
          selected: selected,
          child: Row(
            children: [
              if (leading != null) ...[
                AppIcon(leading, color: AppColors.primary),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyStrong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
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
