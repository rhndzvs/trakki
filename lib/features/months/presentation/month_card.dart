import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../domain/domain.dart';

/// Summary of one month: dates, allowance, days and a status badge.
class MonthCard extends StatelessWidget {
  const MonthCard({super.key, required this.view});

  final MonthView view;

  static (BadgeTone, String) badgeFor(MonthHealth health) => switch (health) {
    MonthHealth.needsFixing => (BadgeTone.error, 'Over 100%'),
    MonthHealth.needsDailyRate => (BadgeTone.neutral, 'Add daily rate'),
    MonthHealth.overBudget => (BadgeTone.error, 'Over budget'),
    MonthHealth.nearLimit => (BadgeTone.warning, 'Near limit'),
    MonthHealth.onTrack => (BadgeTone.success, 'On track'),
  };

  @override
  Widget build(BuildContext context) {
    final inputs = view.record.inputs;
    final (tone, label) = badgeFor(view.health);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  Formatters.monthYear(view.span.start),
                  style: AppTextStyles.sectionTitle,
                ),
                StatusBadge(tone: tone, label: label),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              Formatters.dateRange(view.span.start, view.span.end),
              style: AppTextStyles.label,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.md,
              children: [
                _Stat(
                  label: 'Allowance',
                  value: inputs.dailyRate == null
                      ? 'Not set'
                      : Formatters.currency(view.budget.monthlyAllowance),
                ),
                _Stat(
                  label: 'Internship days',
                  value: '${inputs.internshipDays}',
                ),
                _Stat(label: 'Onsite days', value: '${inputs.onsiteDays}'),
              ],
            ),
            if (!view.insideInternship) ...[
              const SizedBox(height: AppSpacing.md),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.mutedText,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Outside your internship dates. Kept so your entries '
                      "aren't lost.",
                      style: AppTextStyles.label,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.money.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
