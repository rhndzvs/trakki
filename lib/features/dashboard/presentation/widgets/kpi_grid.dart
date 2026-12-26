import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/calculators/dashboard_aggregator.dart';
import '../../../../shared/widgets/cards/kpi_card.dart';

/// Spent and Saved side by side, under Planned income on its own row. All
/// amounts are the same size.
class KpiGrid extends StatelessWidget {
  const KpiGrid({required this.summary, required this.formatter, super.key});

  final DashboardSummary summary;
  final MoneyFormatter formatter;

  /// "Planned", because Home's Income is what was really received.
  static const String incomeLabel = 'Planned income';
  static const String spentLabel = 'Spent';
  static const String savedLabel = 'Saved';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KpiCard(
        label: incomeLabel,
        value: summary.totalIncome,
        formatter: formatter,
      ),
      const SizedBox(height: AppSpacing.cardGap),
      // Equal heights, also when only one amount shrinks to fit.
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: KpiCard(
                label: spentLabel,
                value: summary.totalSpent,
                formatter: formatter,
              ),
            ),
            const SizedBox(width: AppSpacing.cardGap),
            Expanded(
              child: KpiCard(
                label: savedLabel,
                value: summary.totalSaved,
                formatter: formatter,
                valueColor: context.colors.success,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
