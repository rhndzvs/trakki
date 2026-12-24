import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/app_switch_tile.dart';
import '../providers/budget_summary_provider.dart';

/// Unallocated as the headline, with total income and total allocated.
/// When the plan is over the income, a banner above says by exactly how
/// much.
class SummaryCard extends StatelessWidget {
  const SummaryCard({required this.view, super.key});

  final BudgetView view;

  /// Also shown on Notifications, so both always say the same.
  static String overIncomeMessage(Money overBy, MoneyFormatter formatter) =>
      'Your budget is ${formatter.format(overBy)} over your income. '
      'Lower an allocation to fix it.';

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
            message: overIncomeMessage(summary.overAllocatedBy, formatter),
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
              const SizedBox(height: AppSpacing.sm),
              _LeftoverSwitch(view: view),
            ],
          ),
        ),
      ],
    );
  }
}

/// The per-period "add leftover to savings" switch. Disabled, and says
/// why, when there is no savings category for the leftover to go to.
class _LeftoverSwitch extends ConsumerWidget {
  const _LeftoverSwitch({required this.view});

  final BudgetView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canUse = view.hasSavingsCategory;
    return AppSwitchTile(
      label: 'Add leftover to savings',
      helperText: canUse ? null : 'Add a savings category to use this.',
      value: canUse && view.periodBudget.addUnallocatedToSavings,
      onChanged: canUse
          ? (on) async {
              try {
                await ref
                    .read(periodBudgetRepositoryProvider)
                    .setAddUnallocatedToSavings(view.period.key, on);
              } on Object catch (error) {
                debugPrint('Saving the leftover switch failed: $error');
                if (context.mounted) {
                  AppSnackbar.show(
                    context,
                    "We couldn't save that. Please try again.",
                  );
                }
              }
            }
          : null,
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
    // The label takes all the room the amount does not need, and wraps
    // rather than being cut off. The amount keeps its natural width at the
    // right edge, capped at half the row so a huge number never squeezes
    // the label.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(label, style: AppTextStyles.body)),
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: MoneyText(
                amount,
                formatter: view.formatter,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
