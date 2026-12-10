import 'package:material_ui/material_ui.dart';

import 'money_field.dart';
import 'section_card.dart';
import 'settings_controllers.dart';

/// Cost per onsite day and the monthly commute limit.
class CommuteSettingsSection extends StatelessWidget {
  const CommuteSettingsSection({
    super.key,
    required this.commuteRate,
    required this.maxCommute,
    this.title = 'Commute',
    this.framed = true,
  });

  final TextEditingController commuteRate;
  final TextEditingController maxCommute;

  /// Null leaves the title out, when the screen already asks the question.
  final String? title;

  /// False shows the fields without a card around them.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      framed: framed,
      children: [
        MoneyField(
          controller: commuteRate,
          label: 'Cost per onsite day',
          validator: SettingsControllers.requiredMoney,
        ),
        MoneyField(
          controller: maxCommute,
          label: 'Monthly commute limit',
          helper: 'The most set aside for commute in a month.',
          validator: SettingsControllers.requiredMoney,
        ),
      ],
    );
  }
}
