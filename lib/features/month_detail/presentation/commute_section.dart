import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/issue_messages.dart';
import '../../../core/widgets/calculated_field.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/warning_banner.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../domain/domain.dart';
import 'budget_progress_bar.dart';
import 'days_field.dart';

/// Onsite days, with the commute budget, cost and what is left.
class CommuteSection extends StatefulWidget {
  const CommuteSection({
    super.key,
    required this.view,
    required this.commuteRatePerDay,
    required this.onChanged,
  });

  final MonthView view;
  final int commuteRatePerDay;
  final ValueChanged<MonthInputs> onChanged;

  @override
  State<CommuteSection> createState() => _CommuteSectionState();
}

class _CommuteSectionState extends State<CommuteSection> {
  late final _onsite = TextEditingController(
    text: '${widget.view.record.inputs.onsiteDays}',
  );

  @override
  void dispose() {
    _onsite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final commute = widget.view.budget[BudgetCategory.commute];
    final issue = widget.view.budget.issues
        .where((i) => i.type == IssueType.commuteOverBudget)
        .firstOrNull;
    final onsiteDays = widget.view.record.inputs.onsiteDays;

    return SectionCard(
      title: 'Commute',
      subtitle: 'Worked out from your onsite days. Set aside before the split.',
      children: [
        DaysField(
          controller: _onsite,
          label: 'Onsite days',
          max: widget.view.span.dayCount,
          onValid: (d) => widget.onChanged(
            widget.view.record.inputs.copyWith(onsiteDays: d),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CalculatedField(
                label: 'Budget',
                value: Formatters.currency(commute.budget),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: CalculatedField(
                label: 'Cost',
                value: Formatters.currency(commute.actual),
                detail:
                    '$onsiteDays × ${Formatters.currency(widget.commuteRatePerDay)}',
              ),
            ),
          ],
        ),
        BudgetProgressBar(data: commute),
        if (issue != null)
          WarningBanner(
            tone: BannerTone.error,
            message: IssueMessages.of(issue),
          ),
      ],
    );
  }
}
