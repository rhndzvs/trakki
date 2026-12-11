import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/month_health_badge.dart';
import '../../../domain/plan/plan_domain.dart';

/// Summary of one month: dates, allowance, days and a status badge.
class MonthCard extends StatelessWidget {
  const MonthCard({super.key, required this.view, this.onTap});

  final PlanMonthView view;

  /// Opens the month. Null makes the card read-only.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final month = view.month;
    final perDay = [
      for (final r in view.result.categories)
        if (r.category.kind == CategoryKind.perDay) r.category,
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                  MonthHealthBadge(health: view.health),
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
                    value: month.incomeSet
                        ? Formatters.currency(view.result.income)
                        : 'Not set',
                  ),
                  _Stat(label: 'Internship days', value: '${month.workdays}'),
                  for (final c in perDay)
                    _Stat(
                      // The Intern preset's Commute counts onsite days.
                      label: perDay.length == 1
                          ? 'Onsite days'
                          : '${c.name} days',
                      value: '${month.inputFor(c.id)!.days ?? 0}',
                    ),
                ],
              ),
              if (!view.insidePlan) ...[
                const SizedBox(height: AppSpacing.md),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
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
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: AppTextStyles.money.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
