import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/calculators/activity_calculator.dart';
import '../../../../domain/models/category.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/inputs/app_choice_chip.dart';

/// One row of single-select filter chips: All, Income, Transfers when there
/// are any, then one per category (already in sort order). Scrolls sideways
/// when it is wide.
class ActivityFilterBar extends StatelessWidget {
  const ActivityFilterBar({
    required this.selected,
    required this.categories,
    required this.onSelected,
    super.key,
    this.showTransfers = false,
  });

  static const String transfersLabel = 'Transfers';

  /// Whether the period has a transfer, so the chip finds something.
  final bool showTransfers;

  final ActivityFilter selected;
  final List<Category> categories;
  final ValueChanged<ActivityFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = <(String, ActivityFilter, IconData?, Color?)>[
      ('All', const AllActivity(), null, null),
      ('Income', const IncomeActivity(), null, null),
      if (showTransfers)
        (transfersLabel, const TransfersActivity(), null, null),
      for (final c in categories)
        (
          c.name,
          CategoryActivity(c.id),
          AppIcons.forCategoryKey(c.iconKey),
          context.colors.category(c.colorKey),
        ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, (label, filter, icon, color)) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            AppChoiceChip(
              label: label,
              selected: filter == selected,
              icon: icon,
              iconColor: color,
              onSelected: () => onSelected(filter),
            ),
          ],
        ],
      ),
    );
  }
}
