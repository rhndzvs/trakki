import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/issue_messages.dart';
import '../../../core/messages/validation_messages.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/calculated_field.dart';
import '../../../core/widgets/percent_field.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/warning_banner.dart';
import '../../../domain/domain.dart';

/// This month's Savings / Wants / Family Support percentages.
class MonthSplitSection extends StatefulWidget {
  const MonthSplitSection({
    super.key,
    required this.view,
    required this.onChanged,
  });

  final MonthView view;
  final ValueChanged<MonthInputs> onChanged;

  @override
  State<MonthSplitSection> createState() => _MonthSplitSectionState();
}

class _MonthSplitSectionState extends State<MonthSplitSection> {
  MonthInputs get _inputs => widget.view.record.inputs;

  late final _savings = _controller(_inputs.savingsPct);
  late final _wants = _controller(_inputs.wantsPct);
  late final _family = _controller(_inputs.familyPct);

  static TextEditingController _controller(double pct) =>
      TextEditingController(text: Formatters.editablePercent(pct));

  @override
  void dispose() {
    _savings.dispose();
    _wants.dispose();
    _family.dispose();
    super.dispose();
  }

  String? _validate(String? text) {
    final r = parsePercent(text ?? '');
    return r.isOk ? null : ValidationMessages.percent(r.error!);
  }

  void _changed(MonthInputs Function(double pct) apply, String text) {
    final r = parsePercent(text);
    if (r.isOk) widget.onChanged(apply(r.value!));
  }

  @override
  Widget build(BuildContext context) {
    final budget = widget.view.budget;
    final total = allocationBasisPoints(
      _inputs.savingsPct,
      _inputs.wantsPct,
      _inputs.familyPct,
    );
    final error = budget.issues
        .where((i) => i.type == IssueType.overAllocated)
        .firstOrNull;

    return SectionCard(
      title: 'Budget split',
      subtitle: 'How the allowance left after commute is shared this month.',
      children: [
        CalculatedField(
          label: 'To split',
          value: Formatters.currency(budget.distributable),
          detail: 'Allowance minus the commute budget',
        ),
        PercentField(
          controller: _savings,
          label: 'Savings',
          validator: _validate,
          onChanged: (t) => _changed((p) => _inputs.copyWith(savingsPct: p), t),
        ),
        PercentField(
          controller: _wants,
          label: 'Wants',
          validator: _validate,
          onChanged: (t) => _changed((p) => _inputs.copyWith(wantsPct: p), t),
        ),
        PercentField(
          controller: _family,
          label: 'Family Support',
          validator: _validate,
          onChanged: (t) => _changed((p) => _inputs.copyWith(familyPct: p), t),
        ),
        CalculatedField(label: 'Total', value: Formatters.percent(total / 100)),
        if (error != null)
          WarningBanner(
            tone: BannerTone.error,
            message: IssueMessages.of(error),
          )
        else if (total < 10000)
          Text(
            'The other ${Formatters.percent((10000 - total) / 100)} '
            '(${Formatters.currency(budget.unallocated)}) goes to Savings.',
            style: AppTextStyles.label,
          ),
      ],
    );
  }
}
