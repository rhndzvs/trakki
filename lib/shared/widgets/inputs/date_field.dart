import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/date_only.dart';
import 'app_text_field.dart';

/// An editable date. Looks like the other editable fields (white fill,
/// pencil icon, label above) and opens the date picker when tapped. Shows
/// dates in the app's one format (`Nov 3, 2026`) and reports calendar days
/// (`DateOnly`), never a time.
class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.firstDate,
    this.lastDate,
    this.helperText,
    this.errorText,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  /// The earliest and latest days the picker offers. Defaults are wide.
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? helperText;
  final String? errorText;

  static final DateTime _defaultFirst = DateTime.utc(2000);
  static final DateTime _defaultLast = DateTime.utc(2100);

  Future<void> _pick(BuildContext context) async {
    final first = firstDate ?? _defaultFirst;
    final last = lastDate ?? _defaultLast;
    // The picker refuses an initial date outside its range.
    final initial = value.isBefore(first)
        ? first
        : value.isAfter(last)
        ? last
        : value;
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(initial),
      firstDate: _local(first),
      lastDate: _local(last),
      helpText: label,
    );
    if (picked != null) {
      onChanged(DateOnly.of(picked));
    }
  }

  /// The picker works in local dates; the app keeps `DateTime.utc(y, m, d)`.
  static DateTime _local(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AppTextField(
        label: label,
        value: DateFormatter.day(value),
        readOnly: true,
        onTap: () => _pick(context),
        helperText: helperText,
        errorText: errorText,
      ),
    );
  }
}
