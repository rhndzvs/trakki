import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/category_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/budget_summary_provider.dart';
import 'allocation_sheet.dart';

/// Every active category's progress this period. Tapping one opens its
/// allocation for editing.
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
          EmptyState(
            compact: true,
            icon: AppIcons.squaresFour,
            title: 'No categories yet',
            message: 'Add one to start planning.',
            actionLabel: 'Add category',
            // Pushed on top of Budget, so Back returns here.
            onAction: () => context.push(SettingsScreen.categoriesPath),
          )
        else
          for (final (index, line) in lines.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.cardGap),
            CategoryTile(
              line: line,
              formatter: view.formatter,
              onTap: () => AllocationSheet.open(context, line.category),
            ),
          ],
      ],
    );
  }
}
