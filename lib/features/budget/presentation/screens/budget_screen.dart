import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../../../shell/presentation/providers/period_providers.dart';
import '../../../shell/presentation/widgets/period_header.dart';
import '../providers/budget_summary_provider.dart';
import '../widgets/categories_section.dart';
import '../widgets/income_section.dart';
import '../widgets/summary_card.dart';

/// The selected period's income, plan, and category progress.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The period depends on the start day, so wait for the settings.
    final settings = ref.watch(settingsStreamProvider);
    return AppScaffold(
      title: 'Budget',
      body: switch (settings) {
        AsyncValue(hasValue: true) => const _BudgetBody(),
        AsyncValue(hasError: true) => _LoadError(
          onRetry: () => ref.invalidate(settingsStreamProvider),
        ),
        _ => const _Loading(),
      },
    );
  }
}

class _BudgetBody extends ConsumerWidget {
  const _BudgetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(selectedPeriodProvider.select((s) => s.period));
    final view = ref.watch(budgetSummaryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PeriodHeader(),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: switch (view) {
            AsyncData(:final value) => _BudgetList(view: value),
            AsyncError() => _LoadError(
              onRetry: () => ref
                ..invalidate(periodSetupProvider(period.key))
                ..invalidate(budgetSummaryProvider),
            ),
            _ => const _Loading(),
          },
        ),
      ],
    );
  }
}

class _BudgetList extends StatelessWidget {
  const _BudgetList({required this.view});

  final BudgetView view;

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Room for the Add button, so it never covers the last tile.
      padding: EdgeInsets.only(
        bottom: AppScaffold.contentBottomPadding(context),
      ),
      children: [
        // Nothing to add up yet: the empty states below say what to do.
        if (view.summary.hasTotals) ...[
          SummaryCard(view: view),
          const SizedBox(height: AppSpacing.sectionGap),
        ],
        IncomeSection(view: view),
        const SizedBox(height: AppSpacing.sectionGap),
        CategoriesSection(view: view),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox.square(
        dimension: AppIconSize.standard,
        child: CircularProgressIndicator(
          strokeWidth: AppStroke.thin,
          semanticsLabel: 'Loading',
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: AppIcons.warningOctagon,
      message:
          "We couldn't load your budget. Your data is still on this "
          'phone.',
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
