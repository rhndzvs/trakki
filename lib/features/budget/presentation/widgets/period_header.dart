import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/navigation/month_switcher.dart';
import '../providers/selected_period_provider.dart';

/// The period switcher, plus a way back to today's period when the user
/// has moved away from it.
class PeriodHeader extends ConsumerWidget {
  const PeriodHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedPeriodProvider);
    final notifier = ref.read(selectedPeriodProvider.notifier);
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
