import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/category_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../providers/budget_summary_provider.dart';

/// Every active category's progress this period. Read-only for now.
class CategoriesSection extends StatelessWidget {
  const CategoriesSection({required this.view, super.key});

  final BudgetView view;

  @override
  Widget build(BuildContext context) {
    // The summary lines are already in sortOrder (the calculator sorts
    // them), whatever order the repository returned.
    final lines = view.summary.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionHeader(title: 'Categories'),
        const SizedBox(height: AppSpacing.md),
        if (lines.isEmpty)
          const EmptyState(
            icon: AppIcons.squaresFour,
            message:
                'No categories yet. You will be able to add categories in '
                'Settings soon.',
          )
        else
          for (final (index, line) in lines.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.cardGap),
            CategoryTile(line: line, formatter: view.formatter),
          ],
      ],
    );
  }
}
