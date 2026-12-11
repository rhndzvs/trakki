import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import '../formatters/formatters.dart';
import '../messages/validation_messages.dart';
import '../theme/app_text_styles.dart';
import 'calculated_field.dart';
import 'percent_field.dart';
import 'section_card.dart';
import 'settings_controllers.dart';
import 'warning_banner.dart';

/// One percentage field per savings or percentage category, in the plan's
/// order, with a live total.
class AllocationSection extends StatefulWidget {
  const AllocationSection({
    super.key,
    required this.fields,
    this.title = 'Budget split',
    this.framed = true,
    this.isEditing = false,
  });

  final SettingsControllers fields;

  /// Null leaves the title out, when the screen already asks the question.
  final String? title;

  /// False shows the fields without a card around them.
  final bool framed;
  final bool isEditing;

  @override
  State<AllocationSection> createState() => _AllocationSectionState();
}

class _AllocationSectionState extends State<AllocationSection> {
  String? _validate(String? text) {
    final r = parsePercent(text ?? '');
    return r.isOk ? null : ValidationMessages.percent(r.error!);
  }

  void _changed(String _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final fields = widget.fields;
    final total = fields.input.percentTotal;
    final savings = fields.categories
        .where((c) => c.kind == CategoryKind.savings)
        .firstOrNull;

    return SectionCard(
      title: widget.title,
      framed: widget.framed,
      subtitle:
          'How the allowance left after commute is shared. '
          '${widget.isEditing ? 'Used for months added later; each month keeps its own split.' : 'You can change it for each month later.'}',
      children: [
        for (final e in fields.percents.entries)
          PercentField(
            controller: e.value,
            label: fields.categories[e.key].name,
            validator: _validate,
            onChanged: _changed,
          ),
        CalculatedField(
          label: 'Total',
          value: total == null ? '–' : Formatters.percent(total / 100),
        ),
        if (total != null && total > fullPercent)
          WarningBanner(
            tone: BannerTone.error,
            message: ValidationMessages.overAllocated(total),
          )
        else if (total != null && total < fullPercent && savings != null)
          Text(
            'The other ${Formatters.percent((fullPercent - total) / 100)} '
            'goes to ${savings.name}.',
            style: widget.framed
                ? AppTextStyles.label
                : AppTextStyles.labelOnPage,
          ),
      ],
    );
  }
}
