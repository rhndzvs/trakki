import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/usecases/prepare_period.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/navigation/month_switcher.dart';
import '../providers/period_providers.dart';

/// The period switcher, plus a way back to today's period when the user
/// has moved away from it. Shared by every tab that shows a period, so
/// they all move together.
///
/// It also says "Plan copied from …" when opening a period copied a plan
/// in, on whichever tab the period was opened.
class PeriodHeader extends ConsumerStatefulWidget {
  const PeriodHeader({super.key});

  @override
  ConsumerState<PeriodHeader> createState() => _PeriodHeaderState();
}

class _PeriodHeaderState extends ConsumerState<PeriodHeader> {
  /// The setup result already announced, so rebuilds never repeat it.
  PreparedPeriod? _announced;

  /// Shows "Plan copied from …" once for each setup that copied a plan.
  ///
  /// This reads the setup result instead of listening for it to arrive:
  /// the screen's data provider can start setup and see it finish before
  /// this widget rebuilds for the new period, and a listener added after
  /// that would never hear about it. Setup copies only into a period with
  /// no plan, so reopening the period later never announces again.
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
    final selected = ref.watch(selectedPeriodProvider);
    final notifier = ref.read(selectedPeriodProvider.notifier);
    _announceCopy(selected.period);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MonthSwitcher(
          start: selected.period.start,
          end: selected.period.end,
          onPrevious: selected.canGoBack ? notifier.previous : null,
          onNext: selected.canGoForward ? notifier.next : null,
        ),
        if (!selected.isCurrent)
          AppButton(
            label: 'Back to this period',
            variant: AppButtonVariant.text,
            onPressed: notifier.backToCurrent,
          ),
      ],
    );
  }
}
