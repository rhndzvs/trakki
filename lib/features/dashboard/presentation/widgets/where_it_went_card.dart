import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/calculators/dashboard_aggregator.dart';
import '../../../../shared/widgets/cards/chart_card.dart';
import '../../../../shared/widgets/display/app_progress_bar.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/display/status_chip.dart';

/// Every category's total for the range, savings included, with a bar for
/// its share of them all (PRD 6.8). The shares come from
/// [CategoryTotal.shareBasisPoints].
class WhereItWentCard extends StatelessWidget {
  const WhereItWentCard({
    required this.totals,
    required this.formatter,
    super.key,
  });

  /// Not empty. Shown in this order.
  final List<CategoryTotal> totals;
  final MoneyFormatter formatter;

  static const String title = 'Where it went';
  static const String archivedLabel = 'Archived';

  @override
  Widget build(BuildContext context) => ChartCard(
    title: title,
    chart: Column(
      children: [
        for (final (i, total) in totals.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.lg),
          WhereItWentRow(total: total, formatter: formatter),
        ],
      ],
    ),
  );
}

/// One category: icon, name, amount, and its bar. One announcement.
class WhereItWentRow extends StatelessWidget {
  const WhereItWentRow({
    required this.total,
    required this.formatter,
    super.key,
  });

  final CategoryTotal total;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final category = total.category;
    return MergeSemantics(
      child: Row(
        children: [
          CategoryIcon(iconKey: category.iconKey, colorKey: category.colorKey),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              // Stretched, so every bar's track is as wide as the row.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.name,
                          style: AppTextStyles.bodyStrong,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth / 2,
                        ),
                        child: MoneyText(
                          total.actual,
                          formatter: formatter,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
                if (category.archived) ...[
                  const SizedBox(height: AppSpacing.xs),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StatusChip(
                      label: WhereItWentCard.archivedLabel,
                      status: null,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppProgressBar(
                  basisPoints: total.shareBasisPoints,
                  color: CategoryColors.fromKey(category.colorKey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
