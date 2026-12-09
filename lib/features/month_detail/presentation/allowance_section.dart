import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/validation_messages.dart';
import '../../../core/widgets/calculated_field.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/section_card.dart';
import '../../../domain/domain.dart';
import 'days_field.dart';

/// Daily rate and internship days, with the monthly allowance they give.
class AllowanceSection extends StatefulWidget {
  const AllowanceSection({
    super.key,
    required this.view,
    required this.onChanged,
  });

  final MonthView view;
  final ValueChanged<MonthInputs> onChanged;

  @override
  State<AllowanceSection> createState() => _AllowanceSectionState();
}

class _AllowanceSectionState extends State<AllowanceSection> {
  late final _rate = TextEditingController(
    text: _inputs.dailyRate == null
        ? ''
        : Formatters.editableAmount(_inputs.dailyRate!),
  );
  late final _days = TextEditingController(text: '${_inputs.internshipDays}');

  MonthInputs get _inputs => widget.view.record.inputs;

  @override
  void dispose() {
    _rate.dispose();
    _days.dispose();
    super.dispose();
  }

  void _rateChanged(String text) {
    // An empty rate is allowed: the month simply has no allowance yet.
    if (text.trim().isEmpty) {
      widget.onChanged(_inputs.copyWith(dailyRate: () => null));
      return;
    }
    final r = parseMoney(text);
    if (r.isOk) widget.onChanged(_inputs.copyWith(dailyRate: () => r.value));
  }

  @override
  Widget build(BuildContext context) {
    final rate = _inputs.dailyRate;
    return SectionCard(
      title: 'Allowance',
      children: [
        MoneyField(
          controller: _rate,
          label: 'Daily rate',
          helper: rate == null
              ? 'Add your daily rate to plan this month.'
              : null,
          validator: (text) {
            if ((text ?? '').trim().isEmpty) return null;
            final r = parseMoney(text!);
            return r.isOk ? null : ValidationMessages.money(r.error!);
          },
          onChanged: _rateChanged,
        ),
        DaysField(
          controller: _days,
          label: 'Internship days',
          max: widget.view.span.dayCount,
          helper:
              'Starts as the weekdays in this month. Change it for holidays '
              'or days off.',
          onValid: (d) => widget.onChanged(_inputs.copyWith(internshipDays: d)),
        ),
        CalculatedField(
          label: 'Monthly allowance',
          value: Formatters.currency(widget.view.budget.monthlyAllowance),
          detail: rate == null
              ? 'Daily rate not set yet'
              : '${Formatters.currency(rate)} × ${_inputs.internshipDays} days',
        ),
      ],
    );
  }
}
