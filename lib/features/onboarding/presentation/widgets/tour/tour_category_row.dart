import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_palette.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/money/money.dart';
import '../../../../../domain/models/category.dart';
import '../../../../../shared/widgets/display/app_progress_bar.dart';
import '../../../../../shared/widgets/display/category_icon.dart';
import '../../../../../shared/widgets/display/money_text.dart';

/// A compact category line for the tour demos: icon, name, an amount, an
/// optional status chip, and a progress bar in the category's color. The
/// demo passes every number in; this row does no math.
class TourCategoryRow extends StatelessWidget {
  const TourCategoryRow({
    required this.category,
    required this.amount,
    required this.progressBasisPoints,
    super.key,
    this.amountCaption,
    this.chip,
  });

  final Category category;
  final Money amount;
  final int progressBasisPoints;

  /// A word before the amount, such as "Left".
  final String? amountCaption;

  /// Shown under the name, such as a `StatusChip`.
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    final caption = amountCaption;
    final statusChip = chip;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryIcon(iconKey: category.iconKey, colorKey: category.colorKey),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      category.name,
                      style: context.textStyles.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (caption != null) ...[
                    Text(caption, style: context.textStyles.bodySmall),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  MoneyText(amount),
                ],
              ),
              if (statusChip != null) ...[
                const SizedBox(height: AppSpacing.xs),
                statusChip,
              ],
              const SizedBox(height: AppSpacing.xs),
              AppProgressBar(
                basisPoints: progressBasisPoints,
                color: context.colors.category(category.colorKey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
