import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import 'money_field.dart';
import 'section_card.dart';
import 'settings_controllers.dart';

/// Cost per onsite day and the monthly limit of each per-day category
/// (the Intern preset's Commute).
class CommuteSettingsSection extends StatelessWidget {
  const CommuteSettingsSection({
    super.key,
    required this.fields,
    this.title = 'Commute',
    this.framed = true,
  });

  final SettingsControllers fields;

  /// Null leaves the title out, when the screen already asks the question.
  final String? title;

  /// False shows the fields without a card around them.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final perDay = [
      for (var i = 0; i < fields.categories.length; i++)
        if (fields.categories[i].kind == CategoryKind.perDay) i,
    ];
    // With several per-day categories, each field says which it is for.
    String label(int i, String text) =>
        perDay.length > 1 ? '${fields.categories[i].name}: $text' : text;

    return SectionCard(
      title: title,
      framed: framed,
      children: [
        for (final i in perDay) ...[
          MoneyField(
            controller: fields.rates[i]!,
            label: label(i, 'Cost per onsite day'),
            validator: SettingsControllers.requiredMoney,
          ),
          MoneyField(
            controller: fields.caps[i]!,
            label: label(i, 'Monthly commute limit'),
            helper: 'The most set aside for commute in a month.',
            validator: SettingsControllers.requiredMoney,
          ),
        ],
      ],
    );
  }
}
