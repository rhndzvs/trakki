import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/calculators/dashboard_aggregator.dart';
import '../../../../shared/widgets/cards/kpi_card.dart';
import '../../../../shared/widgets/display/category_icon.dart';

/// Total income on its own row, then Total spent, Total saved, and one card
/// per category total, two to a row. An odd last card takes the whole row.
/// All amounts are the same size: Home's one big number is Balance.
class KpiGrid extends StatelessWidget {
  const KpiGrid({
    required this.summary,
    required this.formatter,
    this.showIncomeAndSpent = true,
    super.key,
  });

  final DashboardSummary summary;
  final MoneyFormatter formatter;

  /// False when the Balance card above already shows the same two amounts.
  final bool showIncomeAndSpent;

  static const String archivedCaption = 'Archived';

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      if (showIncomeAndSpent)
        KpiCard(
          label: 'Total spent',
          value: summary.totalSpent,
          formatter: formatter,
        ),
      KpiCard(
        label: 'Total saved',
        value: summary.totalSaved,
        formatter: formatter,
      ),
      for (final total in summary.categoryTotals)
        KpiCard(
          label: total.category.name,
          value: total.actual,
          formatter: formatter,
          leading: CategoryIcon(
            iconKey: total.category.iconKey,
            colorKey: total.category.colorKey,
          ),
          caption: total.category.archived ? archivedCaption : null,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showIncomeAndSpent) ...[
          KpiCard(
            label: 'Total income',
            value: summary.totalIncome,
            formatter: formatter,
          ),
          const SizedBox(height: AppSpacing.cardGap),
        ],
        for (var i = 0; i < cards.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpacing.cardGap),
          if (i + 1 < cards.length)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: AppSpacing.cardGap),
                  Expanded(child: cards[i + 1]),
                ],
              ),
            )
          else
            cards[i],
        ],
      ],
    );
  }
}
