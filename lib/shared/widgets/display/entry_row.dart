import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// The layout of one logged entry: a round icon, a title over a caption, and
/// an amount on the right. `TransactionTile` and Activity's transfers both
/// use it, so their rows always line up.
class EntryRow extends StatelessWidget {
  const EntryRow({
    required this.icon,
    required this.title,
    required this.caption,
    required this.amount,
    super.key,
    this.titleMaxLines = 1,
    this.onTap,
  });

  final Widget icon;
  final String title;
  final String caption;

  /// A `MoneyText`. Never takes more than half the row.
  final Widget amount;

  final int titleMaxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smAll,
        splashColor: context.colors.pressedOverlay,
        highlightColor: context.colors.pressedOverlay,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  _row(context.textStyles, constraints),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(AppTextStyleSet styles, BoxConstraints constraints) => Row(
    children: [
      icon,
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: styles.bodyStrong,
              maxLines: titleMaxLines,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              caption,
              style: styles.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      // Its natural width at the right edge, but at most half
      // the row, so a huge amount never pushes the text off.
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
        child: amount,
      ),
    ],
  );
}
