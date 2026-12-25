import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../domain/calculators/dashboard_range.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../../../../shared/widgets/navigation/month_switcher.dart';

/// Picks a From and a To period for the Overview, each from 24 periods
/// back up to today's. Closes with the [CustomRange], or null.
class CustomRangeSheet extends StatefulWidget {
  const CustomRangeSheet({
    required this.currentPeriod,
    required this.initial,
    super.key,
  });

  final BudgetPeriod currentPeriod;
  final CustomRange initial;

  static Future<CustomRange?> open(
    BuildContext context, {
    required BudgetPeriod currentPeriod,
    required CustomRange initial,
  }) => AppBottomSheet.showBody<CustomRange>(
    context: context,
    builder: (_) =>
        CustomRangeSheet(currentPeriod: currentPeriod, initial: initial),
  );

  static const String fromAfterToMessage =
      'Pick a From month that is not after To.';

  @override
  State<CustomRangeSheet> createState() => _CustomRangeSheetState();
}

class _CustomRangeSheetState extends State<CustomRangeSheet> {
  /// Periods back from today's, 0 to [BudgetPeriod.maxPeriodsBack].
  late int _fromBack;
  late int _toBack;

  String get _currentKey => widget.currentPeriod.key;

  int _backOf(String key) => BudgetPeriod.monthsBetween(key, _currentKey);

  BudgetPeriod _period(int back) => BudgetPeriod.fromKey(
    BudgetPeriod.addMonths(_currentKey, -back),
    widget.currentPeriod.startDay,
  );

  @override
  void initState() {
    super.initState();
    final initial = widget.initial.clamped(_currentKey);
    _fromBack = _backOf(initial.fromKey);
    _toBack = _backOf(initial.toKey);
  }

  CustomRange get _range =>
      CustomRange(fromKey: _period(_fromBack).key, toKey: _period(_toBack).key);

  Widget _switcher(String label, int back, ValueChanged<int> onChanged) {
    final period = _period(back);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.textStyles.label),
        const SizedBox(height: AppSpacing.xs),
        MonthSwitcher(
          start: period.start,
          end: period.end,
          onPrevious: back < BudgetPeriod.maxPeriodsBack
              ? () => onChanged(back + 1)
              : null,
          onNext: back > 0 ? () => onChanged(back - 1) : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _range.validate(_currentKey);
    return AppSheetBody(
      title: 'Custom range',
      footer: AppButton(
        label: 'Save',
        expand: true,
        onPressed: error == null
            ? () => AppBottomSheet.close(context, _range)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _switcher('From', _fromBack, (v) => setState(() => _fromBack = v)),
          const SizedBox(height: AppSpacing.lg),
          _switcher('To', _toBack, (v) => setState(() => _toBack = v)),
          if (error == DashboardRangeError.fromAfterTo) ...[
            const SizedBox(height: AppSpacing.md),
            const WarningBanner(message: CustomRangeSheet.fromAfterToMessage),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
