import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/theme/category_icons.dart';
import '../../../domain/plan/plan_domain.dart';

/// The order the allowance is shared in, shown with the Intern preset's
/// categories: per-day costs first, then the split categories. Each row has the category's icon, color and name.
class SplitPreview extends StatelessWidget {
  const SplitPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('1. Set aside first', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.sm),
            for (final c in internCategories)
              if (c.kind == CategoryKind.perDay) _CategoryRow(c),
            const SizedBox(height: AppSpacing.lg),
            const Text('2. The rest is split', style: AppTextStyles.label),
            for (final c in internCategories)
              if (c.kind.usesPercent) ...[
                const SizedBox(height: AppSpacing.sm),
                _CategoryRow(c),
              ],
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow(this.category);

  final CategoryDraft category;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(category.icon, size: 20, color: category.color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(category.name, style: AppTextStyles.body)),
      ],
    );
  }
}
