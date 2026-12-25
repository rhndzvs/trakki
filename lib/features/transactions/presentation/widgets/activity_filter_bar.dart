import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/calculators/activity_calculator.dart';
import '../../../../domain/models/category.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/inputs/app_choice_chip.dart';

/// One row of single-select filter chips: All, Income, then one per
/// category (already in sort order). Scrolls sideways when it is wide.
class ActivityFilterBar extends StatelessWidget {
  const ActivityFilterBar({
    required this.selected,
    required this.categories,
    required this.onSelected,
    super.key,
  });

  final ActivityFilter selected;
  final List<Category> categories;
  final ValueChanged<ActivityFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = <(String, ActivityFilter, Widget?)>[
      ('All', const AllActivity(), null),
      ('Income', const IncomeActivity(), null),
      for (final c in categories)
        (
          c.name,
          CategoryActivity(c.id),
          AppIcon(
            AppIcons.forCategoryKey(c.iconKey),
            size: AppIconSize.inline,
            color: context.colors.category(c.colorKey),
          ),
        ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, (label, filter, icon)) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            AppChoiceChip(
              label: label,
              selected: filter == selected,
              leading: icon,
              onSelected: () => onSelected(filter),
            ),
          ],
        ],
      ),
    );
  }
}
