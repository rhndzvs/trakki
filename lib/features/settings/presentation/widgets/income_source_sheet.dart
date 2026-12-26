import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/paydays.dart';
import '../../../../domain/usecases/income_actions.dart';
import '../../../../domain/validators/income_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/account_picker.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../../../../shared/widgets/navigation/month_switcher.dart';
import '../../../income/presentation/providers/payday_providers.dart';
import '../providers/income_source_providers.dart';
import 'payday_fields.dart';

/// Adds an income source, or edits one ([existing]) with a way to archive
/// it. Editing shows no amount, because every period keeps its own, changed
/// on the Budget tab. The one exception: a fixed source paid once instead of
/// twice a month, or the other way around, needs a new amount.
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

  static const String newAmountNote =
      'Counts from this month on. Past months keep their amount.';

  static const String archiveQuestion =
      'Archive this income source? This and past months keep their income. '
      'It will not be added to new months.';

  /// Added to [archiveQuestion] while Home still asks about a payday.
  static String waitingNote(DateTime payday) =>
      'You have not confirmed the pay for ${DateFormatter.day(payday)}, and '
      'Home will stop asking about it.';

  static String amountLabel(PayModel model, Paydays paydays) =>
      model == PayModel.perDay
      ? 'Daily rate'
      : paydays.timesPaid > 1
      ? 'Amount each payday'
      : 'Amount each month';

  static String messageFor(IncomeValidationError error) => switch (error) {
    IncomeValidationError.nameEmpty => 'Enter a name.',
    IncomeValidationError.nameTooLong =>
      'Keep the name to ${IncomeValidator.maxNameLength} characters or fewer.',
    IncomeValidationError.amountNotPositive =>
      'Enter an amount greater than 0.',
    IncomeValidationError.startInFuture => 'Pick this month or an earlier one.',
    IncomeValidationError.startTooFarBack =>
      'Pick a month at most ${BudgetPeriod.maxPeriodsBack} months back.',
    IncomeValidationError.paydayOutOfRange =>
      'Enter a day from ${Paydays.minDay} to ${Paydays.maxDay}.',
    IncomeValidationError.paydaysTooClose =>
      'Pick two different days. The first must be '
          '${Paydays.maxFirstOfTwo} or earlier.',
    IncomeValidationError.accountNotAvailable => 'Choose another account.',
  };

  @override
  ConsumerState<IncomeSourceSheet> createState() => _IncomeSourceSheetState();
}

class _IncomeSourceSheetState extends ConsumerState<IncomeSourceSheet> {
  late String _name = widget.existing?.name ?? '';
  late PayModel _payModel = widget.existing?.payModel ?? PayModel.fixed;

  /// When editing, only used while a fixed source is paid another number of
  /// times than before.
  Money? _amount;

  /// What the amount field starts from when editing: the same monthly total.
  Money? _startAmount;

  /// Null while a day is not valid.
  late Paydays? _paydays = widget.existing?.paydays ?? Paydays.none;

  /// For the labels, while a day is not valid.
  late Paydays _lastPaydays = _paydays!;
  late String? _accountId = widget.existing?.accountId;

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

  /// Paid another number of times a month than before, so the amount means
  /// something else now.
  bool get _needsNewAmount {
    final existing = widget.existing;
    return existing != null &&
        existing.payModel == PayModel.fixed &&
        existing.paydays.timesPaid != _lastPaydays.timesPaid;
  }

  void _changePaydays(Paydays? paydays, PaydayView view) => setState(() {
    final before = _lastPaydays.timesPaid;
    _paydays = paydays;
    _lastPaydays = paydays ?? _lastPaydays;
    if (_editing && _lastPaydays.timesPaid != before) {
      final perMonth = view.schedule.expectedNow(widget.existing!)!;
      _amount = _startAmount = Money(perMonth.minor ~/ _lastPaydays.timesPaid);
    }
  });

  IncomeSourceDraft _draft(String startsInPeriod) => IncomeSourceDraft(
    name: _name,
    payModel: _payModel,
    amount: _amount,
    startsInPeriod: startsInPeriod,
    paydays: _lastPaydays,
    accountId: _accountId,
  );

  Future<void> _saveEdit(IncomeSource existing) => _run(
    () => ref
        .read(incomeActionsProvider)
        .edit(
          existing.id,
          name: _name,
          paydays: _lastPaydays,
          accountId: _accountId,
          fixedAmount: _needsNewAmount ? _amount : null,
        ),
    'Saved changes',
  );

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(incomeFormProvider);
    final paydays = ref.watch(paydayViewProvider).value;
    if (form == null || paydays == null) {
      return const SizedBox.shrink();
    }
    var start = form.current;
    for (var i = 0; i < _monthsBack; i++) {
      start = start.previous();
    }
    final existing = widget.existing;
    final error = existing == null
        ? IncomeActions.check(_draft(start.key), currentKey: form.current.key)
        : IncomeValidator.name(_name) ??
              (_needsNewAmount ? IncomeValidator.amount(_amount) : null);
    return AppSheetBody(
      title: _editing ? 'Edit income source' : 'Add income source',
      footer: _footer(
        paydays,
        canSave: error == null && _paydays != null,
        onSave: () => existing == null
            ? _run(
                () => ref.read(incomeActionsProvider).add(_draft(start.key)),
                'Income source added',
              )
            : _saveEdit(existing),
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
            const SizedBox(height: AppSpacing.lg),
            _paydayFields(paydays),
            if (_needsNewAmount) ...[
              const SizedBox(height: AppSpacing.lg),
              ..._amountFields(form, paydays),
            ],
            ..._accountPicker(paydays),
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
            _paydayFields(paydays),
            const SizedBox(height: AppSpacing.lg),
            ..._amountFields(form, paydays),
            ..._accountPicker(paydays),
            const SizedBox(height: AppSpacing.lg),
            Text('Started in', style: context.textStyles.label),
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
              style: context.textStyles.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _paydayFields(PaydayView view) => PaydayFields(
    initial: widget.existing?.paydays ?? Paydays.none,
    onChanged: (paydays) => _changePaydays(paydays, view),
  );

  /// The amount, and what two paydays add up to.
  List<Widget> _amountFields(IncomeFormData form, PaydayView view) {
    final amount = _amount;
    final twice = _payModel == PayModel.fixed && _lastPaydays.timesPaid > 1;
    return [
      AmountField(
        label: IncomeSourceSheet.amountLabel(_payModel, _lastPaydays),
        currencySymbol: form.currencySymbol,
        value: _startAmount,
        helperText: _editing ? IncomeSourceSheet.newAmountNote : null,
        validator: (amount) => IncomeValidator.amount(amount) == null
            ? null
            : IncomeSourceSheet.messageFor(
                IncomeValidationError.amountNotPositive,
              ),
        onChanged: (amount) => setState(() => _amount = amount),
      ),
      if (twice) ...[
        const SizedBox(height: AppSpacing.lg),
        CalculatedField(
          label: 'Comes to each month',
          value: (amount ?? Money.zero).times(_lastPaydays.timesPaid),
          formatter: view.formatter,
        ),
      ],
    ];
  }

  List<Widget> _accountPicker(PaydayView view) {
    final choices = view.accountChoices(keep: widget.existing?.accountId);
    return [
      if (choices.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        AccountPicker(
          label: 'Goes to',
          choices: choices,
          selectedId: _accountId,
          onSelected: (id) => setState(() => _accountId = id),
          onNone: () => setState(() => _accountId = null),
        ),
      ],
    ];
  }

  String _archiveMessage(PaydayView view) {
    for (final payday in view.schedule.waiting(includeHidden: true)) {
      if (payday.source.id == widget.existing!.id) {
        return '${IncomeSourceSheet.archiveQuestion} '
            '${IncomeSourceSheet.waitingNote(payday.date)}';
      }
    }
    return IncomeSourceSheet.archiveQuestion;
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

  Widget _footer(
    PaydayView view, {
    required bool canSave,
    required VoidCallback onSave,
  }) {
    if (_confirmingArchive) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          WarningBanner(
            tone: WarningBannerTone.warning,
            message: _archiveMessage(view),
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
