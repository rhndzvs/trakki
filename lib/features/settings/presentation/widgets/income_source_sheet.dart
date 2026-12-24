import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/usecases/income_actions.dart';
import '../../../../domain/validators/income_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../../../../shared/widgets/navigation/month_switcher.dart';
import '../providers/income_source_providers.dart';

/// Adds an income source, or renames one ([existing]) with a way to archive
/// it. Editing shows no amount: every period keeps its own, changed on the
/// Budget tab.
///
/// Every rule comes from `IncomeActions.check` / `IncomeValidator`, which
/// also run before writing, so Save is enabled only when the save can
/// succeed. The form keeps its own state and starts from [existing] once,
/// so data streaming in never overwrites what the user is typing.
class IncomeSourceSheet extends ConsumerStatefulWidget {
  const IncomeSourceSheet({super.key, this.existing});

  final IncomeSource? existing;

  static Future<void> open(
    BuildContext context, {
    IncomeSource? existing,
  }) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => IncomeSourceSheet(existing: existing),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String startHelper =
      'Pick an earlier month to include past income.';

  static const String amountNote =
      'To change the amount for a month, open that month on the Budget tab.';

  static const String archiveQuestion =
      'Archive this income source? This and past months keep their income. '
      'It will not be added to new months.';

  static String messageFor(IncomeValidationError error) => switch (error) {
    IncomeValidationError.nameEmpty => 'Enter a name.',
    IncomeValidationError.nameTooLong =>
      'Keep the name to ${IncomeValidator.maxNameLength} characters or fewer.',
    IncomeValidationError.amountNotPositive =>
      'Enter an amount greater than 0.',
    IncomeValidationError.startInFuture => 'Pick this month or an earlier one.',
    IncomeValidationError.startTooFarBack =>
      'Pick a month at most ${BudgetPeriod.maxPeriodsBack} months back.',
  };

  @override
  ConsumerState<IncomeSourceSheet> createState() => _IncomeSourceSheetState();
}

class _IncomeSourceSheetState extends ConsumerState<IncomeSourceSheet> {
  late String _name = widget.existing?.name ?? '';
  PayModel _payModel = PayModel.fixed;
  Money? _amount;

  /// The start, as periods before today's (0 is today's period). Kept as
  /// an offset so it stays valid while settings stream in.
  int _monthsBack = 0;

  bool _saving = false;
  bool _failed = false;
  bool _confirmingArchive = false;

  bool get _editing => widget.existing != null;

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await action();
      if (mounted) {
        AppBottomSheet.close(context, done);
      }
    } on Object catch (error) {
      debugPrint('Saving the income source failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
          _confirmingArchive = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(incomeFormProvider);
    if (form == null) {
      return const SizedBox.shrink();
    }
    var start = form.current;
    for (var i = 0; i < _monthsBack; i++) {
      start = start.previous();
    }
    final existing = widget.existing;
    final error = existing == null
        ? IncomeActions.check(
            IncomeSourceDraft(
              name: _name,
              payModel: _payModel,
              amount: _amount,
              startsInPeriod: start.key,
            ),
            currentKey: form.current.key,
          )
        : IncomeValidator.name(_name);
    final actions = ref.read(incomeActionsProvider);
    return AppSheetBody(
      title: _editing ? 'Edit income source' : 'Add income source',
      footer: _footer(
        canSave: error == null,
        onSave: () => existing == null
            ? _run(
                () => actions.add(
                  IncomeSourceDraft(
                    name: _name,
                    payModel: _payModel,
                    amount: _amount,
                    startsInPeriod: start.key,
                  ),
                ),
                'Income source added',
              )
            : _run(() => actions.rename(existing.id, _name), 'Saved changes'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _nameField(),
          const SizedBox(height: AppSpacing.lg),
          if (existing != null) ...[
            CalculatedField.text(
              label: 'Pay model',
              text: payModelLabel(existing.payModel),
              helperText: IncomeSourceSheet.amountNote,
            ),
          ] else ...[
            AppSegmentedControl<PayModel>(
              segments: const [
                AppSegment(value: PayModel.fixed, label: 'Fixed amount'),
                AppSegment(value: PayModel.perDay, label: 'Per day'),
              ],
              selected: _payModel,
              onChanged: (model) => setState(() => _payModel = model),
            ),
            const SizedBox(height: AppSpacing.lg),
            AmountField(
              label: _payModel == PayModel.perDay
                  ? 'Daily rate'
                  : 'Amount each month',
              currencySymbol: form.currencySymbol,
              value: null,
              validator: (amount) => amount == null || !amount.isPositive
                  ? IncomeSourceSheet.messageFor(
                      IncomeValidationError.amountNotPositive,
                    )
                  : null,
              onChanged: (amount) => setState(() => _amount = amount),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Started in', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            MonthSwitcher(
              start: start.start,
              end: start.end,
              onPrevious: _monthsBack < BudgetPeriod.maxPeriodsBack
                  ? () => setState(() => _monthsBack++)
                  : null,
              onNext: _monthsBack > 0
                  ? () => setState(() => _monthsBack--)
                  : null,
            ),
            Text(
              IncomeSourceSheet.startHelper,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _nameField() => AppTextField(
    label: 'Name',
    value: widget.existing?.name ?? '',
    textCapitalization: TextCapitalization.sentences,
    validator: (text) {
      final error = IncomeValidator.name(text);
      return error == null ? null : IncomeSourceSheet.messageFor(error);
    },
    onChanged: (text) => setState(() => _name = text),
  );

  Widget _footer({required bool canSave, required VoidCallback onSave}) {
    if (_confirmingArchive) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const WarningBanner(
            tone: WarningBannerTone.warning,
            message: IncomeSourceSheet.archiveQuestion,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Keep it',
                  variant: AppButtonVariant.tonal,
                  expand: true,
                  onPressed: _saving
                      ? null
                      : () => setState(() => _confirmingArchive = false),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Archive',
                  icon: AppIcons.archive,
                  expand: true,
                  isLoading: _saving,
                  onPressed: () => _run(
                    () => ref
                        .read(incomeActionsProvider)
                        .archive(widget.existing!.id),
                    'Archived',
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_failed) ...[
          const WarningBanner(
            message:
                "We couldn't save that. Nothing was changed. Please try "
                'again.',
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton(
          label: 'Save',
          expand: true,
          isLoading: _saving,
          onPressed: canSave && !_saving ? onSave : null,
        ),
        if (_editing)
          AppButton(
            label: 'Archive',
            icon: AppIcons.archive,
            variant: AppButtonVariant.text,
            onPressed: _saving
                ? null
                : () => setState(() => _confirmingArchive = true),
          ),
      ],
    );
  }
}
