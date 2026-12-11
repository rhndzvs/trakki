import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/validation_messages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/calculated_field.dart';
import '../../../core/widgets/issue_banner.dart';
import '../../../core/widgets/percent_field.dart';
import '../../../core/widgets/section_card.dart';
import '../../../domain/plan/plan_domain.dart';

/// This month's percentage for each savings and percentage category, in
/// the plan's order.
class MonthSplitSection extends StatefulWidget {
  const MonthSplitSection({
    super.key,
    required this.view,
    required this.onChanged,
  });

  final PlanMonthView view;
  final ValueChanged<PlanMonth> onChanged;

  @override
  State<MonthSplitSection> createState() => _MonthSplitSectionState();
}

class _MonthSplitSectionState extends State<MonthSplitSection> {
  /// The month's percentage categories, fixed when the section is built.
  late final _categories = [
    for (final r in widget.view.result.categories)
      if (r.category.kind.usesPercent) r.category,
  ];

  late final _controllers = {
    for (final c in _categories)
      c.id: TextEditingController(
        text: Formatters.editablePercent(
          (widget.view.month.inputFor(c.id)?.pct ?? 0) / 100,
        ),
      ),
  };

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validate(String? text) {
    final r = parsePercent(text ?? '');
    return r.isOk ? null : ValidationMessages.percent(r.error!);
  }

  void _changed(Category category, String text) {
    final r = parsePercentHundredths(text);
    if (!r.isOk) return;
    widget.onChanged(
      widget.view.month.withInput(
        category.id,
        (i) => i.copyWith(pct: () => r.value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.view.result;
    final total = result.percentTotal;
    final savings = result.savings?.category;
    final error = result.issues
        .where((i) => i.type == PlanIssueType.overAllocated)
        .firstOrNull;

    return SectionCard(
      title: 'Budget split',
      icon: Icons.donut_large_rounded,
      iconColor: AppColors.primary,
      subtitle: 'How the allowance left after commute is shared this month.',
      children: [
        CalculatedField(
          label: 'To split',
          value: Formatters.currency(result.distributable),
          detail: 'Allowance minus the commute budget',
        ),
        for (final c in _categories)
          PercentField(
            controller: _controllers[c.id]!,
            label: c.name,
            validator: _validate,
            onChanged: (t) => _changed(c, t),
          ),
        CalculatedField(label: 'Total', value: Formatters.percent(total / 100)),
        if (error != null)
          IssueBanner(issue: error, result: result)
        else if (total < fullPercent && savings != null)
          Text(
            'The other ${Formatters.percent((fullPercent - total) / 100)} '
            '(${Formatters.currency(result.unallocated)}) goes to '
            '${savings.name}.',
            style: AppTextStyles.label,
          ),
      ],
    );
  }
}
