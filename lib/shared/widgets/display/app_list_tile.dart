import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// One row in a grouped list, such as a Settings entry: an optional
/// [leading] widget, a title, an optional subtitle, and an optional
/// [trailing] widget. At least 56 dp tall; long text ends with an
/// ellipsis. With [onTap] the whole row is pressable.
///
/// When the subtitle loads later than the row, set [reserveSubtitle]: the
/// row then keeps an empty subtitle line while [subtitle] is null, so
/// nothing moves when the text arrives.
///
/// The title is one line; set [titleMaxLines] where it must wrap instead of
/// being cut off at large text sizes.
///
/// It has no background of its own, so it sits on the card it is in.
class AppListTile extends StatelessWidget {
  const AppListTile({
    required this.title,
    super.key,
    this.titleMaxLines = 1,
    this.leading,
    this.subtitle,
    this.reserveSubtitle = false,
    this.trailing,
    this.onTap,
  });

  final String title;
  final int titleMaxLines;
  final String? subtitle;
  final bool reserveSubtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lead = leading;
    final trail = trailing;
    // A space, not an empty text: Flutter rounds an empty line's height
    // differently, so the row could move by 1 dp when the text arrives.
    final sub = subtitle ?? (reserveSubtitle ? ' ' : null);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSpacing.listTileMinHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            if (lead != null) ...[lead, const SizedBox(width: AppSpacing.md)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyStrong,
                    maxLines: titleMaxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      // Screen readers skip the reserved line.
                      semanticsLabel: subtitle == null ? '' : null,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (trail != null) ...[const SizedBox(width: AppSpacing.sm), trail],
          ],
        ),
      ),
    );
    if (onTap == null) {
      return row;
    }
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smAll,
        splashColor: AppElevation.pressedOverlay,
        highlightColor: AppElevation.pressedOverlay,
        child: row,
      ),
    );
  }
}
