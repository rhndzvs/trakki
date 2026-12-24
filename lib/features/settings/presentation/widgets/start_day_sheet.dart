import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/count_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';

/// Changes the day each budget month starts on (1 to 28). Saving resets the
/// viewed period to the one containing today (`selectedPeriodProvider`
/// follows the start day). Existing period keys are never rewritten; the
/// `ChangeStartDay` use case keeps income sources counting in today's period.
class StartDaySheet extends ConsumerStatefulWidget {
  const StartDaySheet({super.key});

  static Future<void> open(BuildContext context) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => const StartDaySheet(),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static String warning(int day) =>
      'Your months will start on day $day. Existing budgets stay, but '
      'transactions near the month edges may move to a different month. '
      'Workdays and onsite days you entered for this month stay with the old '
      'month, so this month starts empty.';

  @override
  ConsumerState<StartDaySheet> createState() => _StartDaySheetState();
}

class _StartDaySheetState extends ConsumerState<StartDaySheet> {
  /// Null until the user changes it, so a settings update never overwrites
  /// what they picked.
  int? _day;

  /// False while the field shows an error: [_day] then still holds the last
  /// valid day, which is not what the screen shows.
  bool _dayValid = true;
  bool _saving = false;
  bool _failed = false;

  Future<void> _save(int day) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref.read(changeStartDayProvider)(day);
      if (mounted) {
        AppBottomSheet.close(context, 'Months now start on day $day');
      }
    } on Object catch (error) {
      debugPrint('Saving the start day failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(settingsStreamProvider).value?.periodStartDay;
    final day = _day ?? saved;
    final changed = _dayValid && day != null && day != saved;
    return AppSheetBody(
      title: 'Month starts on',
      footer: AppButton(
        label: 'Save',
        expand: true,
        isLoading: _saving,
        onPressed: changed && !_saving ? () => _save(day) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          CountField(
            label: 'Day of the month',
            value: day,
            min: 1,
            max: 28,
            helperText: 'The day each budget month begins, like a payday.',
            onChanged: (value) => setState(() => _day = value),
            onValidityChanged: (valid) {
              if (valid != _dayValid) {
                setState(() => _dayValid = valid);
              }
            },
          ),
          if (changed) ...[
            const SizedBox(height: AppSpacing.md),
            WarningBanner(
              tone: WarningBannerTone.warning,
              message: StartDaySheet.warning(day),
            ),
          ],
          if (_failed) ...[
            const SizedBox(height: AppSpacing.md),
            const WarningBanner(
              message: "We couldn't save that. Please try again.",
            ),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
