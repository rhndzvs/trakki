import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/issue_messages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/warning_banner.dart';
import '../../../domain/plan/plan_domain.dart';
import 'chart_descriptions.dart';
import '../../../core/widgets/month_switcher.dart';
import 'split_donut.dart';
import 'split_legend.dart';

/// One month's budget split as a donut, with arrows to switch month.
class BudgetSplitCard extends StatelessWidget {
  const BudgetSplitCard({
    super.key,
    required this.choice,
    required this.onPick,
    required this.onOpenMonth,
  });

  final PlanMonthChoice choice;
  final ValueChanged<PlanMonthView> onPick;
  final ValueChanged<PlanMonthView> onOpenMonth;

  @override
  Widget build(BuildContext context) {
    final month = choice.month;
    final split = choice.split;
    final prev = choice.previous;
    final next = choice.next;
    final monthName = Formatters.monthName(month.span.start);
    final blocking = split.blockingIssue;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Budget split',
                style: AppTextStyles.sectionTitle,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            MonthSwitcher(
              label: Formatters.monthYear(month.span.start),
              onPrevious: prev == null ? null : () => onPick(prev),
              onNext: next == null ? null : () => onPick(next),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (blocking != null)
              WarningBanner(
                tone: BannerTone.error,
                message: IssueMessages.headline(blocking, month.result),
                detail: IssueMessages.nextStep(blocking, month.result),
                actionLabel: 'Open $monthName',
                onAction: () => onOpenMonth(month),
              )
            else if (split.isEmpty)
              _NoAllowance(
                monthName: monthName,
                onOpen: () => onOpenMonth(month),
              )
            else ...[
              Center(
                child: Semantics(
                  container: true,
                  label: ChartDescriptions.split(month, split),
                  excludeSemantics: true,
                  child: SplitDonut(month: month, split: split),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ExcludeSemantics(
                child: SplitLegend(month: month, split: split),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoAllowance extends StatelessWidget {
  const _NoAllowance({required this.monthName, required this.onOpen});

  final String monthName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    // Spacing, not a box inside the card, sets it apart.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          const Icon(
            Icons.donut_large_rounded,
            size: AppSpacing.xxxl,
            color: AppColors.mutedOnTint,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'No allowance in $monthName yet. Add a daily rate to see how it '
            'is split.',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(onPressed: onOpen, child: Text('Open $monthName')),
        ],
      ),
    );
  }
}
