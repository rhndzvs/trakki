import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/domain.dart';
import 'setup_step.dart';

/// Everything setup will save, one row per step, each with an Edit button
/// that jumps back to that step.
class SetupReview extends StatelessWidget {
  const SetupReview({super.key, required this.settings, required this.onEdit});

  final BudgetSettings settings;
  final ValueChanged<SetupStep> onEdit;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final months = generateMonths(s.internshipStart, s.internshipEnd).length;
    final weekdays = countWeekdays(s.internshipStart, s.internshipEnd);
    final splitTotal = allocationBasisPoints(
      s.defaultSavingsPct,
      s.defaultWantsPct,
      s.defaultFamilyPct,
    );

    final rows = [
      _ReviewRow(
        step: SetupStep.dates,
        label: 'Internship dates',
        value: Formatters.dateRange(s.internshipStart, s.internshipEnd),
        detail:
            '$months ${months == 1 ? 'month' : 'months'} · '
            '$weekdays ${weekdays == 1 ? 'weekday' : 'weekdays'}',
        onEdit: onEdit,
      ),
      _ReviewRow(
        step: SetupStep.dailyRate,
        label: 'Daily rate',
        value: s.defaultDailyRate == null
            ? 'Not set yet'
            : Formatters.currency(s.defaultDailyRate!),
        detail: s.defaultDailyRate == null
            ? 'You can add it to each month later.'
            : null,
        onEdit: onEdit,
      ),
      _ReviewRow(
        step: SetupStep.commute,
        label: 'Commute',
        value: '${Formatters.currency(s.commuteRatePerDay)} per onsite day',
        detail:
            'Up to ${Formatters.currency(s.maxMonthlyCommuteBudget)} a month',
        onEdit: onEdit,
      ),
      _ReviewRow(
        step: SetupStep.split,
        label: 'Budget split',
        value:
            'Savings ${Formatters.percent(s.defaultSavingsPct)} · '
            'Wants ${Formatters.percent(s.defaultWantsPct)} · '
            'Family Support ${Formatters.percent(s.defaultFamilyPct)}',
        detail: splitTotal < 10000
            ? 'The other ${Formatters.percent((10000 - splitTotal) / 100)} '
                  'goes to Savings.'
            : null,
        onEdit: onEdit,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  indent: AppSpacing.cardPadding,
                  endIndent: AppSpacing.cardPadding,
                ),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.step,
    required this.label,
    required this.value,
    required this.onEdit,
    this.detail,
  });

  final SetupStep step;
  final String label;
  final String value;
  final String? detail;
  final ValueChanged<SetupStep> onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.cardPadding,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  value,
                  style: AppTextStyles.money.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(detail!, style: AppTextStyles.caption),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: () => onEdit(step),
            child: Text('Edit', semanticsLabel: 'Edit ${label.toLowerCase()}'),
          ),
        ],
      ),
    );
  }
}
