import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/messages/issue_messages.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/widgets/warning_banner.dart';
import '../../../domain/domain.dart';
import 'budget_progress_bar.dart';
import 'entry_tile.dart';

/// Budget, progress and itemized entries for Savings, Wants or Family
/// Support.
class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.category,
    required this.view,
    required this.onAdd,
    required this.onDelete,
  });

  final BudgetCategory category;
  final MonthView view;
  final VoidCallback onAdd;
  final ValueChanged<Entry> onDelete;

  @override
  Widget build(BuildContext context) {
    final data = view.budget[category];
    final entries = view.entries.where((e) => e.category == category).toList();
    final isSavings = category == BudgetCategory.savings;
    final issue = view.budget.issues
        .where((i) => i.category == category)
        .firstOrNull;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: category.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Semantics(
                  header: true,
                  child: Text(
                    category.label,
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.md,
              children: [
                _Figure(isSavings ? 'Goal' : 'Budget', data.budget),
                _Figure(isSavings ? 'Saved' : 'Spent', data.actual),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            BudgetProgressBar(data: data),
            if (issue != null) ...[
              const SizedBox(height: AppSpacing.md),
              WarningBanner(
                tone: issue.type == IssueType.nearLimit
                    ? BannerTone.warning
                    : BannerTone.error,
                message: IssueMessages.of(issue),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (entries.isEmpty)
              Text(
                isSavings ? 'Nothing saved yet.' : 'No spending recorded yet.',
                style: AppTextStyles.label,
              )
            else
              for (final e in entries)
                EntryTile(entry: e, onDelete: () => onDelete(e)),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text('Add ${category.label}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.centavos);

  final String label;
  final int centavos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(
          Formatters.currency(centavos),
          style: AppTextStyles.money.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
