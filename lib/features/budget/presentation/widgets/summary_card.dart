import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../providers/budget_summary_provider.dart';

/// Unallocated as the headline, with total income and total allocated.
/// When the plan is over the income, a banner above says by exactly how
/// much.
class SummaryCard extends StatelessWidget {
  const SummaryCard({required this.view, super.key});

  final BudgetView view;

  @override
  Widget build(BuildContext context) {
    final summary = view.summary;
    final formatter = view.formatter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (summary.isOverAllocated) ...[
          // overAllocatedBy, never the unallocated value: they can differ
          // by rounding (ARCHITECTURE.md section 9).
          WarningBanner(
            message:
                'Your budget is ${formatter.format(summary.overAllocatedBy)} '
                'over your income. Lower an allocation to fix it.',
          ),
          const SizedBox(height: AppSpacing.cardGap),
        ],
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Unallocated',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              MoneyText(
                summary.unallocated,
                style: AppTextStyles.display,
                formatter: formatter,
              ),
              const SizedBox(height: AppSpacing.md),
              _Row(
                label: 'Total income',
                amount: summary.totalIncome,
                view: view,
              ),
              _Row(
                label: 'Total allocated',
                amount: summary.totalAllocated,
                view: view,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.amount, required this.view});

  final String label;
  final Money amount;
  final BudgetView view;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            flex: 2,
            child: MoneyText(
              amount,
              formatter: view.formatter,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
