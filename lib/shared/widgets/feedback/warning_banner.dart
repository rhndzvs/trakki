import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

enum WarningBannerTone {
  /// Something to watch, such as "near limit".
  warning(AppColors.warningContainer, AppColors.warning, AppIcons.warning),

  /// Something is wrong and needs fixing.
  danger(AppColors.dangerContainer, AppColors.danger, AppIcons.warningOctagon);

  const WarningBannerTone(this.background, this.iconColor, this.icon);

  final Color background;
  final Color iconColor;
  final IconData icon;
}

/// An inline warning or error: icon plus text on a status container color.
/// Screen readers announce it when it appears.
class WarningBanner extends StatelessWidget {
  const WarningBanner({
    required this.message,
    super.key,
    this.tone = WarningBannerTone.danger,
  });

  final String message;
  final WarningBannerTone tone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: AppRadius.smAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(tone.icon, size: AppIconSize.inline, color: tone.iconColor),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
