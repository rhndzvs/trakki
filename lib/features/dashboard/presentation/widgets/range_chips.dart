import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/calculators/dashboard_range.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../shared/widgets/inputs/app_choice_chip.dart';
import '../providers/dashboard_providers.dart';
import 'custom_range_sheet.dart';

/// This period, Last 3, Last 6, All time, and Custom, in one row that
/// scrolls sideways. Custom opens [CustomRangeSheet].
class RangeChips extends ConsumerWidget {
  const RangeChips({required this.currentPeriod, super.key});

  final BudgetPeriod currentPeriod;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(dashboardRangeProvider);
    final notifier = ref.read(dashboardRangeProvider.notifier);

    Future<void> openCustom() async {
      final picked = await CustomRangeSheet.open(
        context,
        currentPeriod: currentPeriod,
        initial: range is CustomRange
            ? range
            : CustomRange(fromKey: currentPeriod.key, toKey: currentPeriod.key),
      );
      if (picked != null) {
        notifier.select(picked);
      }
    }

    final chips = <(String, bool, VoidCallback)>[
      (
        'This period',
        range is ThisPeriodRange,
        () => notifier.select(const ThisPeriodRange()),
      ),
      (
        'Last 3',
        range == const LastPeriodsRange(3),
        () => notifier.select(const LastPeriodsRange(3)),
      ),
      (
        'Last 6',
        range == const LastPeriodsRange(6),
        () => notifier.select(const LastPeriodsRange(6)),
      ),
      (
        'All time',
        range is AllTimeRange,
        () => notifier.select(const AllTimeRange()),
      ),
      ('Custom', range is CustomRange, openCustom),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (label, selected, onTap) in chips) ...[
            AppChoiceChip(label: label, selected: selected, onSelected: onTap),
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
