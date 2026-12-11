import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/plan/plan_domain.dart';
import 'setup_step.dart';

/// Everything setup will save, one row per step, each with an Edit button
/// that jumps back to that step.
class SetupReview extends StatelessWidget {
  const SetupReview({super.key, required this.draft, required this.onEdit});

  final PlanDraft draft;
  final ValueChanged<SetupStep> onEdit;

  @override
  Widget build(BuildContext context) {
    final d = draft;
    final end = d.endDate!;
    final months = MonthRef.of(end).monthsAfter(MonthRef.of(d.startDate)) + 1;
    final weekdays = countWeekdays(d.startDate, end);
    final split = [
      for (final c in d.categories)
        if (c.kind.usesPercent) c,
    ];
    final splitTotal = split.fold(0, (s, c) => s + c.defaultPct!);
    final savings = split.firstWhere((c) => c.kind == CategoryKind.savings);
    final rate = d.defaultDailyRate;

    final rows = [
      _ReviewRow(
        step: SetupStep.dates,
        label: 'Internship dates',
        value: Formatters.dateRange(d.startDate, end),
        detail:
            '$months ${months == 1 ? 'month' : 'months'} · '
            '$weekdays ${weekdays == 1 ? 'weekday' : 'weekdays'}',
        onEdit: onEdit,
      ),
      _ReviewRow(
        step: SetupStep.dailyRate,
        label: 'Daily rate',
        value: rate == null ? 'Not set yet' : Formatters.currency(rate),
        detail: rate == null ? 'You can add it to each month later.' : null,
        onEdit: onEdit,
      ),
      for (final c in d.categories)
        if (c.kind == CategoryKind.perDay)
          _ReviewRow(
            step: SetupStep.commute,
            label: c.name,
            value: '${Formatters.currency(c.ratePerDay!)} per onsite day',
            detail: 'Up to ${Formatters.currency(c.monthlyCap!)} a month',
            onEdit: onEdit,
          ),
      _ReviewRow(
        step: SetupStep.split,
        label: 'Budget split',
        value: split
            .map((c) => '${c.name} ${Formatters.percent(c.defaultPct! / 100)}')
            .join(' · '),
        detail: splitTotal < fullPercent
            ? 'The other '
                  '${Formatters.percent((fullPercent - splitTotal) / 100)} '
                  'goes to ${savings.name}.'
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
