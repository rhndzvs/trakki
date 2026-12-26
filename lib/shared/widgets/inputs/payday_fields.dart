import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../domain/models/income_source.dart';
import '../../../domain/models/paydays.dart';
import '../../../domain/validators/income_validator.dart';
import 'app_segmented_control.dart';
import 'count_field.dart';

/// When an income source pays: no set date, one day of the month, or two.
class PaydayFields extends StatefulWidget {
  const PaydayFields({
    required this.initial,
    required this.onChanged,
    super.key,
  });

  final Paydays initial;

  /// Called with null while a day is not valid.
  final ValueChanged<Paydays?> onChanged;

  static const String label = 'Payday';
  static const String noDate = 'No set date';
  static const String once = 'Once a month';
  static const String twice = 'Twice a month';
  static const String noDateHelper =
      "Home won't ask about it. Log the pay with + when it arrives.";
  static const String lastDayHelper =
      'In a shorter month, this means its last day.';

  /// The days a new source starts with.
  static const int firstDefault = 15;
  static const int secondDefault = 30;

  /// What a source's amount means with these paydays. The same label wherever
  /// an income source is added.
  static String amountLabel(PayModel model, Paydays paydays) =>
      model == PayModel.perDay
      ? 'Daily rate'
      : paydays.timesPaid > 1
      ? 'Amount each payday'
      : 'Amount each month';

  static const String monthlyLabel = 'Comes to each month';

  static String messageFor(IncomeValidationError error) =>
      error == IncomeValidationError.paydaysTooClose
      ? 'Pick two different days. The first must be '
            '${Paydays.maxFirstOfTwo} or earlier.'
      : 'Enter a day from ${Paydays.minDay} to ${Paydays.maxDay}.';

  @override
  State<PaydayFields> createState() => _PaydayFieldsState();
}

class _PaydayFieldsState extends State<PaydayFields> {
  late int _times = widget.initial.days.length;
  late int _first = widget.initial.first ?? PaydayFields.firstDefault;
  late int _second = widget.initial.second ?? PaydayFields.secondDefault;
  bool _firstValid = true;
  bool _secondValid = true;

  /// The days in order, whichever field each was typed in.
  Paydays get _paydays => switch (_times) {
    0 => Paydays.none,
    1 => Paydays.once(_first),
    _ when _first <= _second => Paydays.twice(_first, _second),
    _ => Paydays.twice(_second, _first),
  };

  bool get _fieldsValid =>
      _times == 0 || (_firstValid && (_times == 1 || _secondValid));

  void _change(VoidCallback change) {
    setState(change);
    final paydays = _paydays;
    widget.onChanged(
      _fieldsValid && IncomeValidator.paydays(paydays) == null ? paydays : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _fieldsValid ? IncomeValidator.paydays(_paydays) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(PaydayFields.label, style: context.textStyles.label),
        const SizedBox(height: AppSpacing.xs),
        AppSegmentedControl<int>(
          segments: const [
            AppSegment(value: 0, label: PaydayFields.noDate),
            AppSegment(value: 1, label: PaydayFields.once),
            AppSegment(value: 2, label: PaydayFields.twice),
          ],
          selected: _times,
          // The fields are built again with their last valid day.
          onChanged: (times) => _change(() {
            _times = times;
            _firstValid = _secondValid = true;
          }),
        ),
        if (_times == 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(PaydayFields.noDateHelper, style: context.textStyles.bodySmall),
        ],
        if (_times > 0) ...[
          const SizedBox(height: AppSpacing.lg),
          _day(
            label: _times == 1 ? 'Day of the month' : 'First day',
            value: _first,
            onChanged: (day) => _change(() => _first = day),
            onValidityChanged: (valid) => _change(() => _firstValid = valid),
          ),
        ],
        if (_times == 2) ...[
          const SizedBox(height: AppSpacing.lg),
          _day(
            label: 'Second day',
            value: _second,
            onChanged: (day) => _change(() => _second = day),
            onValidityChanged: (valid) => _change(() => _secondValid = valid),
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            liveRegion: true,
            child: Text(
              PaydayFields.messageFor(error),
              style: context.textStyles.bodySmall.copyWith(
                color: context.colors.danger,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _day({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
    required ValueChanged<bool> onValidityChanged,
  }) => CountField(
    // A new field for another number of paydays.
    key: ValueKey((_times, label)),
    label: label,
    value: value,
    min: Paydays.minDay,
    max: Paydays.maxDay,
    // Every month has a day 28.
    helperText: value > 28 ? PaydayFields.lastDayHelper : null,
    onChanged: onChanged,
    onValidityChanged: onValidityChanged,
  );
}
