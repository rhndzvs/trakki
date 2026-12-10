import 'package:material_ui/material_ui.dart';

import 'money_field.dart';
import 'section_card.dart';
import 'settings_controllers.dart';

/// The default daily rate. Optional: months can set their own.
class DailyRateSection extends StatelessWidget {
  const DailyRateSection({
    super.key,
    required this.controller,
    this.title = 'Allowance',
    this.framed = true,
    this.prominent = false,
    this.isEditing = false,
  });

  final TextEditingController controller;

  /// Null leaves the title out, when the screen already asks the question.
  final String? title;

  /// False shows the fields without a card around them.
  final bool framed;

  /// Shows the amount large and focuses it, when it is the only question on
  /// the screen.
  final bool prominent;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      framed: framed,
      children: [
        MoneyField(
          controller: controller,
          label: 'Daily rate (optional)',
          helper: isEditing
              ? 'Used for months added later. Each month keeps its own rate.'
              : "Leave empty if you don't know it yet. You can set it for "
                    'each month.',
          validator: SettingsControllers.optionalMoney,
          large: prominent,
          autofocus: prominent,
        ),
      ],
    );
  }
}
