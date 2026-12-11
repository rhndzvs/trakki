import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/theme/category_icons.dart';
import '../../../core/widgets/calculated_field.dart';
import '../../../core/widgets/issue_banner.dart';
import '../../../core/widgets/section_card.dart';
import '../../../domain/plan/plan_domain.dart';
import 'budget_progress_bar.dart';
import 'days_field.dart';

/// A per-day category (the Intern preset's Commute): its days, with the
/// budget, the cost and what is left.
class CommuteSection extends StatefulWidget {
  const CommuteSection({
    super.key,
    required this.view,
    required this.category,
    required this.onChanged,
  });

  final PlanMonthView view;
  final Category category;
  final ValueChanged<PlanMonth> onChanged;

  @override
  State<CommuteSection> createState() => _CommuteSectionState();
}

class _CommuteSectionState extends State<CommuteSection> {
  late final _days = TextEditingController(text: '$_daysValue');

  int get _daysValue =>
      widget.view.month.inputFor(widget.category.id)?.days ?? 0;

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final result = widget.view.result;
    final data = result[category.id]!;
    final issue = result.issues
        .where((i) => i.categoryId == category.id)
        .firstOrNull;
    final rate = switch (category.rule) {
      PerDayRule(:final ratePerDay) => ratePerDay,
      _ => 0,
    };

    return SectionCard(
      title: category.name,
      icon: category.icon,
      iconColor: category.color,
      subtitle: 'Worked out from your onsite days. Set aside before the split.',
      children: [
        DaysField(
          controller: _days,
          label: 'Onsite days',
          max: widget.view.span.dayCount,
          onValid: (d) => widget.onChanged(
            widget.view.month.withInput(
              category.id,
              (i) => i.copyWith(days: () => d),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CalculatedField(
                label: 'Budget',
                value: Formatters.currency(data.budget),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: CalculatedField(
                label: 'Cost',
                value: Formatters.currency(data.actual),
                detail: '$_daysValue × ${Formatters.currency(rate)}',
              ),
            ),
          ],
        ),
        BudgetProgressBar(data: data),
        if (issue != null) IssueBanner(issue: issue, result: result),
      ],
    );
  }
}
