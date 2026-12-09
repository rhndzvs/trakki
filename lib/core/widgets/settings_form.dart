import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../formatters/formatters.dart';
import '../messages/validation_messages.dart';
import '../theme/app_spacing.dart';
import 'allocation_section.dart';
import 'calculated_field.dart';
import 'date_field.dart';
import 'money_field.dart';
import 'section_card.dart';

/// Edits [BudgetSettings]. Used by first-run Setup and by Settings.
class SettingsForm extends StatefulWidget {
  const SettingsForm({
    super.key,
    required this.initial,
    required this.submitLabel,
    required this.onSubmit,
    this.isEditing = false,
  });

  final BudgetSettings initial;
  final String submitLabel;
  final Future<void> Function(BudgetSettings settings) onSubmit;

  /// Shows notes about how changes affect months that already exist.
  final bool isEditing;

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _start = widget.initial.internshipStart;
  late DateTime _end = widget.initial.internshipEnd;
  late final _dailyRate = _amount(widget.initial.defaultDailyRate);
  late final _commuteRate = _amount(widget.initial.commuteRatePerDay);
  late final _maxCommute = _amount(widget.initial.maxMonthlyCommuteBudget);
  late final _savings = _percent(widget.initial.defaultSavingsPct);
  late final _wants = _percent(widget.initial.defaultWantsPct);
  late final _family = _percent(widget.initial.defaultFamilyPct);
  bool _saving = false;

  static TextEditingController _amount(int? centavos) => TextEditingController(
    text: centavos == null ? '' : Formatters.editableAmount(centavos),
  );

  static TextEditingController _percent(double value) =>
      TextEditingController(text: Formatters.editablePercent(value));

  @override
  void dispose() {
    for (final c in [
      _dailyRate,
      _commuteRate,
      _maxCommute,
      _savings,
      _wants,
      _family,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _datesValid => !_end.isBefore(_start);

  String? _requiredMoney(String? text) {
    final r = parseMoney(text ?? '');
    return r.isOk ? null : ValidationMessages.money(r.error!);
  }

  String? _optionalMoney(String? text) =>
      (text ?? '').trim().isEmpty ? null : _requiredMoney(text);

  void _showFixFields() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Some details need fixing. Check the messages under the '
            'fields, then try again.',
          ),
        ),
      );
  }

  Future<void> _submit() async {
    final fieldsOk = _formKey.currentState!.validate();
    final pct = [_savings, _wants, _family].map((c) => parsePercent(c.text));
    if (!fieldsOk || !_datesValid || pct.any((r) => !r.isOk)) {
      return _showFixFields();
    }

    final [savings, wants, family] = pct.map((r) => r.value!).toList();
    if (isOverAllocated(savings, wants, family)) return _showFixFields();

    final rateText = _dailyRate.text.trim();
    final settings = BudgetSettings(
      internshipStart: _start,
      internshipEnd: _end,
      commuteRatePerDay: parseMoney(_commuteRate.text).value!,
      maxMonthlyCommuteBudget: parseMoney(_maxCommute.text).value!,
      defaultDailyRate: rateText.isEmpty ? null : parseMoney(rateText).value,
      defaultSavingsPct: savings,
      defaultWantsPct: wants,
      defaultFamilyPct: family,
    );
    if (settings.validate().isNotEmpty) return _showFixFields();

    setState(() => _saving = true);
    try {
      await widget.onSubmit(settings);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Couldn't save your settings. Nothing was changed. Try again.",
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final months = _datesValid ? generateMonths(_start, _end).length : 0;
    final weekdays = _datesValid ? countWeekdays(_start, _end) : 0;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: 'Internship dates',
            subtitle: widget.isEditing
                ? 'Changing dates never deletes a month. Months outside the '
                      'new dates stay in your list.'
                : null,
            children: [
              DateField(
                label: 'Start date',
                value: _start,
                onChanged: (d) => setState(() => _start = d),
              ),
              DateField(
                label: 'End date',
                value: _end,
                onChanged: (d) => setState(() => _end = d),
                errorText: _datesValid
                    ? null
                    : ValidationMessages.endBeforeStart,
              ),
              Row(
                children: [
                  Expanded(
                    child: CalculatedField(label: 'Months', value: '$months'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: CalculatedField(
                      label: 'Weekdays',
                      value: '$weekdays',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'Allowance',
            children: [
              MoneyField(
                controller: _dailyRate,
                label: 'Daily rate (optional)',
                helper: widget.isEditing
                    ? 'Used for months added later. Each month keeps its own rate.'
                    : "Leave empty if you don't know it yet. You can set it for "
                          'each month.',
                validator: _optionalMoney,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: 'Commute',
            children: [
              MoneyField(
                controller: _commuteRate,
                label: 'Cost per onsite day',
                validator: _requiredMoney,
              ),
              MoneyField(
                controller: _maxCommute,
                label: 'Monthly commute limit',
                helper: 'The most set aside for commute in a month.',
                validator: _requiredMoney,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AllocationSection(
            savings: _savings,
            wants: _wants,
            family: _family,
            isEditing: widget.isEditing,
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
