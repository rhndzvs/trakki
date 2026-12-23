import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/category_status_calculator.dart';
import '../../../../domain/calculators/left_to_spend.dart';
import '../../../../domain/calculators/period_summary.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/display/category_tile.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/display/status_chip.dart';

/// What is left of today's period's spending plan, in total and for each
/// category (PRD 6.12). It never follows Home's range chips.
class LeftToSpendCard extends StatelessWidget {
  const LeftToSpendCard({
    required this.left,
    required this.period,
    required this.formatter,
    super.key,
  });

  final LeftToSpend left;

  /// Today's period, named on the card.
  final BudgetPeriod period;
  final MoneyFormatter formatter;

  static const String title = 'Left to spend';
  static const String scopeNote =
      'Spending categories only. Savings and per-unit costs are not included.';
  static const String noCategories =
      'No spending categories yet. Add one in Settings.';
  static const String noIncome =
      "No income for this period yet. Add it on Budget to see what's left to "
      'spend.';
  static const String nothingPlanned =
      'Nothing planned for spending yet. Set amounts on Budget.';

  static String periodLabel(BudgetPeriod period) =>
      'This period only: ${DateFormatter.range(period.start, period.end)}';

  @override
  Widget build(BuildContext context) {
    final secondary = AppTextStyles.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final message = switch (left.state) {
      LeftToSpendState.noCategories => noCategories,
      LeftToSpendState.noIncome => noIncome,
      LeftToSpendState.nothingPlanned => nothingPlanned,
      LeftToSpendState.ready => null,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(title: title),
          Text(periodLabel(period), style: secondary),
          const SizedBox(height: AppSpacing.sm),
          if (message != null)
            Text(message, style: AppTextStyles.body)
          else ...[
            _Total(left: left, formatter: formatter),
            const SizedBox(height: AppSpacing.xs),
            Text(scopeNote, style: secondary),
            const SizedBox(height: AppSpacing.sm),
            for (final line in left.lines)
              _CategoryRow(line: line, formatter: formatter),
          ],
        ],
      ),
    );
  }
}

/// The headline. Over the plan it reads "Over by ₱320.00" with an icon,
/// never a minus amount.
class _Total extends StatelessWidget {
  const _Total({required this.left, required this.formatter});

  final LeftToSpend left;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    // Shrinks instead of being cut off: this figure must always be whole.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: left.isOver
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExcludeSemantics(
                  child: AppIcon(
                    AppIcons.warningOctagon,
                    size: AppIconSize.large,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Over by ${formatter.format(left.overBy)}',
                  style: AppTextStyles.money(AppTextStyles.display),
                  maxLines: 1,
                ),
              ],
            )
          : MoneyText(
              left.total,
              formatter: formatter,
              style: AppTextStyles.display,
            ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.line, required this.formatter});

  final CategoryLine line;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final category = line.category;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        // The amount moves below the name when both do not fit on one line
        // (large text, long names), so neither is squeezed.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CategoryIcon(
                  iconKey: category.iconKey,
                  colorKey: category.colorKey,
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        category.name,
                        style: AppTextStyles.bodyStrong,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (category.archived) ...[
                        const SizedBox(height: AppSpacing.xs),
                        const StatusChip(label: 'Archived', status: null),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (line.isNotSet)
              const StatusChip(label: 'Not set', status: null)
            else if (line.status == CategoryStatus.over)
              StatusChip(
                label: CategoryTile.statusLabel(line, formatter),
                status: line.status,
              )
            else
              MoneyText(line.remaining, formatter: formatter),
          ],
        ),
      ),
    );
  }
}
