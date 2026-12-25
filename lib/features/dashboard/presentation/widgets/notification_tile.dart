import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/calculators/period_summary.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/display/category_tile.dart';
import '../../../../shared/widgets/display/status_chip.dart';
import '../../../budget/presentation/widgets/summary_card.dart';

/// One item on the Notifications screen (PRD 6.14): an icon beside the
/// text, in a card that opens Budget. Read out as one button.
class NotificationTile extends StatelessWidget {
  const NotificationTile._({
    required this.leading,
    required this.content,
    required this.onTap,
  });

  /// The plan is [overBy] over the income, in Budget's own words.
  factory NotificationTile.overIncome({
    required Money overBy,
    required MoneyFormatter formatter,
    required VoidCallback onTap,
  }) => NotificationTile._(
    leading: Builder(
      builder: (context) => AppIcon(
        AppIcons.warningOctagon,
        size: AppIconSize.large,
        color: context.colors.danger,
      ),
    ),
    content: Builder(
      builder: (context) => Text(
        SummaryCard.overIncomeMessage(overBy, formatter),
        style: context.textStyles.bodySmall.copyWith(
          color: context.colors.textPrimary,
        ),
      ),
    ),
    onTap: onTap,
  );

  /// A category near or over its limit, with Budget's own status label.
  factory NotificationTile.category({
    required CategoryLine line,
    required MoneyFormatter formatter,
    required VoidCallback onTap,
  }) => NotificationTile._(
    leading: CategoryIcon(
      iconKey: line.category.iconKey,
      colorKey: line.category.colorKey,
    ),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Builder(
          builder: (context) => Text(
            line.category.name,
            style: context.textStyles.bodyStrong,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            StatusChip(
              label: CategoryTile.statusLabel(line, formatter),
              status: line.status,
            ),
            if (line.category.archived)
              const StatusChip(label: 'Archived', status: null),
          ],
        ),
      ],
    ),
    onTap: onTap,
  );

  final Widget leading;
  final Widget content;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          const SizedBox(width: AppSpacing.md),
          Expanded(child: content),
        ],
      ),
    ),
  );
}
