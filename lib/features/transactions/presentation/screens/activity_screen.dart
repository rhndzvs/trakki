import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/activity_calculator.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../../../shell/presentation/providers/period_providers.dart';
import '../../../shell/presentation/widgets/period_header.dart';
import '../providers/transaction_providers.dart';
import '../widgets/activity_filter_bar.dart';
import '../widgets/activity_list.dart';

/// The viewed period's transactions and transfers, grouped by day. Shares
/// the period with the Budget tab, so both always show the same one.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider);
    return AppScaffold(
      title: 'Activity',
      body: switch (settings) {
        AsyncValue(hasValue: true) => const _ActivityBody(),
        AsyncValue(hasError: true) => _LoadError(
          onRetry: () => ref.invalidate(settingsStreamProvider),
        ),
        _ => const _Loading(),
      },
    );
  }
}

class _ActivityBody extends ConsumerWidget {
  const _ActivityBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(selectedPeriodProvider.select((s) => s.period));
    final view = ref.watch(activityViewProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PeriodHeader(),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: switch (view) {
            AsyncData(:final value) => _Content(view: value),
            AsyncError() => _LoadError(
              onRetry: () => ref
                ..invalidate(periodSetupProvider(period.key))
                ..invalidate(activityViewProvider),
            ),
            _ => const _Loading(),
          },
        ),
      ],
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.view});

  final ActivityView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = view.summary;
    if (!summary.hasAnyInPeriod) {
      return view.isCurrentPeriod
          ? const EmptyState(
              icon: AppIcons.receipt,
              title: 'Nothing logged yet',
              message: 'Tap + to add an expense or income.',
            )
          : const EmptyState(
              icon: AppIcons.receipt,
              title: 'Nothing logged in this period',
              message: 'Tap + and pick a date in this period.',
            );
    }
    final notifier = ref.read(activityFilterProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActivityFilterBar(
          selected: view.filter,
          categories: view.filterCategories,
          showTransfers: summary.hasTransfers,
          onSelected: notifier.select,
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: summary.isEmpty
              ? EmptyState(
                  icon: AppIcons.receipt,
                  message: 'Nothing here for this filter.',
                  actionLabel: 'Show all',
                  onAction: () => notifier.select(const AllActivity()),
                )
              : ActivityList(view: view),
        ),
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
      icon: AppIcons.warning,
      message: "We couldn't load your transactions. Please try again.",
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
