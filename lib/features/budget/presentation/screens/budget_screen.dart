import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/usecases/prepare_period.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/budget_summary_provider.dart';
import '../providers/selected_period_provider.dart';
import '../widgets/categories_section.dart';
import '../widgets/income_section.dart';
import '../widgets/period_header.dart';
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

class _BudgetBody extends ConsumerStatefulWidget {
  const _BudgetBody();

  @override
  ConsumerState<_BudgetBody> createState() => _BudgetBodyState();
}

class _BudgetBodyState extends ConsumerState<_BudgetBody> {
  /// The setup result already announced, so rebuilds never repeat it.
  PreparedPeriod? _announced;

  /// Shows "Plan copied from …" once for each setup that copied a plan.
  ///
  /// This reads the setup result instead of listening for it to arrive:
  /// the summary provider can start setup and see it finish before this
  /// widget rebuilds for the new period, and a listener added after that
  /// would never hear about it. Setup copies only into a period with no
  /// plan, so reopening the period later never announces again.
  void _announceCopy(BudgetPeriod period) {
    final setup = ref.watch(periodSetupProvider(period.key)).value;
    final from = setup?.copiedFrom;
    if (setup == null || from == null || identical(setup, _announced)) {
      return;
    }
    _announced = setup;
    final source = BudgetPeriod.fromKey(from, period.startDay);
    final message =
        'Plan copied from ${DateFormatter.range(source.start, source.end)}. '
        'Edit anything you like.';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppSnackbar.show(context, message);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final period = ref.watch(selectedPeriodProvider.select((s) => s.period));
    _announceCopy(period);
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
        SummaryCard(view: view),
        const SizedBox(height: AppSpacing.sectionGap),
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
