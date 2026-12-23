import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../domain/calculators/getting_started.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../shell/presentation/app_tab.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_sheet.dart';

/// The three first steps, each done or still to do. Home shows it until all
/// three are done.
class GettingStartedCard extends ConsumerWidget {
  const GettingStartedCard({required this.steps, super.key});

  final GettingStarted steps;

  static const String title = 'Getting started';
  static const String doneLabel = 'Done';
  static const String toDoLabel = 'To do';

  static String stepTitle(GettingStartedStep step) => switch (step) {
    GettingStartedStep.addIncome => 'Add your income',
    GettingStartedStep.planBudget => 'Plan your budget',
    GettingStartedStep.logExpense => 'Log your first expense',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The sheet opens complete only once the categories are loaded, the
    // same rule as the Add button.
    final canAdd = ref.watch(
      allCategoriesProvider.select((c) => c.hasValue || c.hasError),
    );

    // Screens are pushed on top of Home, so Back returns here.
    VoidCallback? actionFor(GettingStartedStep step) => switch (step) {
      GettingStartedStep.addIncome => () => context.push(
        SettingsScreen.incomePath,
      ),
      GettingStartedStep.planBudget => () => context.push(
        steps.hasActiveCategory
            ? AppTab.budget.path
            : SettingsScreen.categoriesPath,
      ),
      GettingStartedStep.logExpense =>
        canAdd ? () => TransactionSheet.open(context) : null,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: title),
          Text(
            '${steps.done.length} of ${GettingStartedStep.values.length} done',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final step in GettingStartedStep.values)
            _StepRow(
              title: stepTitle(step),
              done: steps.isDone(step),
              onTap: actionFor(step),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.done,
    required this.onTap,
  });

  final String title;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // One announcement per step: "Add your income, Done".
    return MergeSemantics(
      child: Semantics(
        button: !done,
        child: AppListTile(
          leading: done
              ? const AppIcon(AppIcons.checkCircle, color: AppColors.success)
              : const AppIcon(AppIcons.circle, color: AppColors.textSecondary),
          title: title,
          // Room for the whole title at 2x text on a small phone.
          titleMaxLines: 3,
          subtitle: done
              ? GettingStartedCard.doneLabel
              : GettingStartedCard.toDoLabel,
          trailing: done
              ? null
              : const AppIcon(
                  AppIcons.caretRight,
                  size: AppIconSize.inline,
                  color: AppColors.textSecondary,
                ),
          onTap: done ? null : onTap,
        ),
      ),
    );
  }
}
