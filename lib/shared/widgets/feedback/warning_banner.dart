import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

enum WarningBannerTone {
  /// Something to watch, such as "near limit".
  warning(AppIcons.warning),

  /// Something is wrong and needs fixing.
  danger(AppIcons.warningOctagon);

  const WarningBannerTone(this.icon);

  final IconData icon;

  /// The banner's background and its icon's color.
  (Color, Color) _colors(AppPalette colors) => switch (this) {
    warning => (colors.warningContainer, colors.warning),
    danger => (colors.dangerContainer, colors.danger),
  };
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
    final colors = context.colors;
    final (background, iconColor) = tone._colors(colors);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.smAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(tone.icon, size: AppIconSize.inline, color: iconColor),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: context.textStyles.bodySmall.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
