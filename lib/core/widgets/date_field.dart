import 'package:material_ui/material_ui.dart';

import '../formatters/formatters.dart';
import '../theme/app_spacing.dart';

/// Editable date. Looks like a text field; tapping opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  /// Limits for the picker. Default to a wide range.
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      helpText: label,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, ${Formatters.date(value)}. Tap to change.',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: errorText,
            errorMaxLines: 3,
            suffixIcon: const Icon(Icons.calendar_today_rounded),
          ),
          child: Text(Formatters.date(value)),
        ),
      ),
    );
  }
}
