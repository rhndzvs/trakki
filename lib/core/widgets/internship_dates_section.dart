import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import '../messages/validation_messages.dart';
import '../theme/app_spacing.dart';
import 'calculated_field.dart';
import 'date_field.dart';
import 'section_card.dart';

/// Start and end date, with the months and weekdays they cover. Any start
/// date works, including one in the past.
class InternshipDatesSection extends StatelessWidget {
  const InternshipDatesSection({
    super.key,
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
    this.title = 'Internship dates',
    this.framed = true,
    this.isEditing = false,
  });

  final DateTime start;
  final DateTime end;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;

  /// Null leaves the title out, when the screen already asks the question.
  final String? title;

  /// False shows the fields without a card around them.
  final bool framed;

  /// Shows a note about how changes affect months that already exist.
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final valid = !end.isBefore(start);
    final months = valid
        ? MonthRef.of(end).monthsAfter(MonthRef.of(start)) + 1
        : 0;
    final weekdays = valid ? countWeekdays(start, end) : 0;

    return SectionCard(
      title: title,
      framed: framed,
      subtitle: isEditing
          ? 'Changing dates never deletes a month. Months outside the new '
                'dates stay in your list.'
          : null,
      children: [
        DateField(label: 'Start date', value: start, onChanged: onStartChanged),
        DateField(
          label: 'End date',
          value: end,
          onChanged: onEndChanged,
          errorText: valid ? null : ValidationMessages.endBeforeStart,
        ),
        Row(
          children: [
            Expanded(
              child: CalculatedField(label: 'Months', value: '$months'),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: CalculatedField(label: 'Weekdays', value: '$weekdays'),
            ),
          ],
        ),
      ],
    );
  }
}
