import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../formatters/formatters.dart';
import '../messages/validation_messages.dart';
import '../theme/app_text_styles.dart';
import 'calculated_field.dart';
import 'percent_field.dart';
import 'section_card.dart';
import 'warning_banner.dart';

/// Savings / Wants / Family Support percentage inputs with a live total.
class AllocationSection extends StatefulWidget {
  const AllocationSection({
    super.key,
    required this.savings,
    required this.wants,
    required this.family,
    this.title = 'Budget split',
    this.framed = true,
    this.isEditing = false,
  });

  final TextEditingController savings;
  final TextEditingController wants;
  final TextEditingController family;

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
    final parsed = [
      widget.savings,
      widget.wants,
      widget.family,
    ].map((c) => parsePercent(c.text)).toList();
    final allValid = parsed.every((r) => r.isOk);
    final total = allValid
        ? allocationBasisPoints(
            parsed[0].value!,
            parsed[1].value!,
            parsed[2].value!,
          )
        : null;

    return SectionCard(
      title: widget.title,
      framed: widget.framed,
      subtitle:
          'How the allowance left after commute is shared. '
          '${widget.isEditing ? 'Used for months added later; each month keeps its own split.' : 'You can change it for each month later.'}',
      children: [
        PercentField(
          controller: widget.savings,
          label: 'Savings',
          validator: _validate,
          onChanged: _changed,
        ),
        PercentField(
          controller: widget.wants,
          label: 'Wants',
          validator: _validate,
          onChanged: _changed,
        ),
        PercentField(
          controller: widget.family,
          label: 'Family Support',
          validator: _validate,
          onChanged: _changed,
        ),
        CalculatedField(
          label: 'Total',
          value: total == null ? '–' : Formatters.percent(total / 100),
        ),
        if (total != null && total > 10000)
          WarningBanner(
            tone: BannerTone.error,
            message: ValidationMessages.overAllocated(total),
          )
        else if (total != null && total < 10000)
          Text(
            'The other ${Formatters.percent((10000 - total) / 100)} '
            'goes to Savings.',
            style: widget.framed
                ? AppTextStyles.label
                : AppTextStyles.labelOnPage,
          ),
      ],
    );
  }
}
