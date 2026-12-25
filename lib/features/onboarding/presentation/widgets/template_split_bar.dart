import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/models/allocation.dart';
import '../../../../domain/templates/starter_template.dart';

/// How a starting plan splits income: one segment per category, in its color
/// and as wide as its percent. Decorative, so screen readers skip it: the
/// template's description says the percentages in words.
class TemplateSplitBar extends StatelessWidget {
  const TemplateSplitBar({required this.categories, super.key});

  /// Percent allocations only.
  final List<TemplateCategory> categories;

  @override
  Widget build(BuildContext context) {
    assert(
      categories.every((c) => c.allocationMode == AllocationMode.percent),
      'a fixed amount has no share of the bar',
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.fullAll,
        child: SizedBox(
          height: AppSpacing.sm,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppStroke.thin,
            children: [
              for (final category in categories)
                Expanded(
                  flex: category.allocationValue,
                  child: ColoredBox(
                    color: context.colors.category(category.colorKey),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
