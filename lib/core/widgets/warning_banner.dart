import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum BannerTone { warning, error, info }

/// Full-width tinted message with an icon: what happened and what to do.
///
/// Optionally a second line ([detail]) with the next step, an action button,
/// and a close button ([onDismiss]).
class WarningBanner extends StatelessWidget {
  const WarningBanner({
    super.key,
    required this.tone,
    required this.message,
    this.detail,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final BannerTone tone;
  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (tone) {
      BannerTone.warning => (AppColors.warning, Icons.warning_amber_rounded),
      BannerTone.error => (AppColors.error, Icons.error_rounded),
      // Slate, not brand pink: pink is never a status color.
      BannerTone.info => (AppColors.mutedOnTint, Icons.info_outline_rounded),
    };
    final hasAction = actionLabel != null && onAction != null;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        onDismiss == null ? AppSpacing.md : 0,
        hasAction ? 0 : AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: detail == null
                      ? AppTextStyles.body
                      : AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    detail!,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.mutedOnTint,
                    ),
                  ),
                ],
                if (hasAction)
                  // Lined up with the text: the button's own padding is
                  // taken off on the left.
                  Transform.translate(
                    offset: const Offset(-AppSpacing.md, 0),
                    child: TextButton(
                      onPressed: onAction,
                      child: Text(actionLabel!),
                    ),
                  ),
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              tooltip: 'Dismiss',
              icon: const Icon(Icons.close_rounded, size: 20),
              color: AppColors.mutedOnTint,
            ),
        ],
      ),
    );
  }
}
