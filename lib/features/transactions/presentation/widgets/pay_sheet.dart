import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/payday_schedule.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/transaction.dart';
import '../../../../domain/usecases/payday_actions.dart';
import '../../../../domain/usecases/transaction_actions.dart';
import '../../../../domain/validators/transaction_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/account_picker.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_choice_chip.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/date_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../../../income/presentation/providers/payday_providers.dart';
import '../../../shell/presentation/providers/period_providers.dart';
import 'transaction_sheet.dart';

/// What the user typed before or after choosing a source in the Add sheet,
/// so changing the choice loses nothing. Null means not touched.
typedef TypedPay = ({Money? amount, DateTime? date, String note});

/// Pay from an income source: receives it ([payday], or a [source] picked in
/// the Add sheet), or edits received pay ([existing]) with a way to undo it.
///
/// The same rules run before writing (`PaydayActions`,
/// `TransactionActions`), so Save is enabled only when the save can succeed.
/// The form keeps its own state, so data streaming in never overwrites it.
class PaySheet extends ConsumerStatefulWidget {
  const PaySheet.forPayday(Payday this.payday, {super.key})
    : existing = null,
      source = null,
      typed = null,
      onTyped = null,
      header = null;

  const PaySheet.edit(Transaction this.existing, {super.key})
    : payday = null,
      source = null,
      typed = null,
      onTyped = null,
      header = null;

  /// Inside the Add sheet, under its own [header].
  const PaySheet.add({
    required IncomeSource this.source,
    required TypedPay this.typed,
    required ValueChanged<TypedPay> this.onTyped,
    required Widget this.header,
    super.key,
  }) : payday = null,
       existing = null;

  final Payday? payday;
  final Transaction? existing;
  final IncomeSource? source;
  final TypedPay? typed;
  final ValueChanged<TypedPay>? onTyped;

  /// Shown under the amount.
  final Widget? header;

  static Future<void> open(
    BuildContext context, {
    Payday? payday,
    Transaction? existing,
  }) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => existing != null
          ? PaySheet.edit(existing)
          : PaySheet.forPayday(payday!),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String receivedMessage = 'Pay received';
  static const String chooseAccount = 'Choose an account, or None.';
  static const String chooseAnswer = 'Choose Yes or No.';
  static const String staysSame = 'Your Balance stays the same.';
  static const String skipLabel = 'Skip this payday';
  static const String skipQuestion =
      "Skip this payday? Home won't ask about it again. Your budget stays "
      'the same.';

  static String includesQuestion(Account account) =>
      "Does ${account.name}'s amount already include this pay?";

  static String budgetNote(String expected) =>
      'Your budget still plans with $expected.';

  @override
  ConsumerState<PaySheet> createState() => _PaySheetState();
}

enum _Asking { nothing, skip, delete }

class _PaySheetState extends ConsumerState<PaySheet> {
  bool _started = false;

  /// The amount the field starts from. Changes only while the user has not
  /// typed one.
  Money? _startAmount;
  Money? _amount;
  bool _typedAmount = false;

  /// Null for a source with no set date.
  DateTime? _payday;

  /// The account the user tapped, with a null id for "None". Null until they
  /// tap one.
  ({String? id})? _pickedAccount;

  /// Whether an account's amount already has this pay in it. Only counts for
  /// the account it was asked about.
  ({String accountId, bool yes})? _includes;

  /// Null means the day it starts from.
  DateTime? _date;
  String _note = '';

  bool _saving = false;
  bool _failed = false;
  _Asking _asking = _Asking.nothing;

  bool get _editing => widget.existing != null;

  /// Fills the form once, from the first complete view.
  void _start(PaydayView view, IncomeSource source) {
    if (_started) {
      return;
    }
    _started = true;
    final existing = widget.existing;
    if (existing != null) {
      _payday = existing.payday;
      _amount = _startAmount = existing.amount;
      _date = existing.occurredOn;
      _note = existing.note ?? '';
      return;
    }
    _payday = widget.payday?.date ?? view.schedule.suggestedFor(source)?.date;
    final typed = widget.typed;
    _typedAmount = typed?.amount != null;
    _amount = _startAmount = typed?.amount ?? _expected(view, source);
    _date = typed?.date;
    _note = typed?.note ?? '';
  }

  /// What the budget expects, or null when it is not known or is zero.
  Money? _expected(PaydayView view, IncomeSource source) {
    final payday = _payday;
    final expected = payday == null
        ? view.schedule.expectedNow(source)
        : view.schedule.expectedOn(source, payday);
    return expected == null || expected.isZero ? null : expected;
  }

  void _changed(VoidCallback change) {
    setState(change);
    widget.onTyped?.call((
      amount: _typedAmount ? _amount : null,
      date: _date,
      note: _note,
    ));
  }

  void _pickPayday(PaydayView view, IncomeSource source, DateTime date) =>
      setState(() {
        _payday = date;
        if (!_typedAmount) {
          _amount = _startAmount = _expected(view, source);
        }
      });

  /// The day the pay arrived: what the user picked, else the payday, or today
  /// when that is still to come.
  DateTime _receivedOn(DateTime today) {
    final payday = _payday;
    return _date ?? (payday == null || payday.isAfter(today) ? today : payday);
  }

  /// The chosen account, with a null id for "None". Null while the user
  /// still has to choose.
  ({String? id})? _account(PaydayView view, IncomeSource source) {
    final picked = _pickedAccount;
    if (picked != null) {
      return picked;
    }
    if (_editing) {
      return (id: widget.existing!.accountId);
    }
    final own = view.accountById(source.accountId);
    if (own != null && !own.archived) {
      return (id: own.id);
    }
    // With no active account there is nothing to choose.
    return view.accountChoices().isEmpty ? (id: null) : null;
  }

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
      debugPrint('Saving the pay failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
          _asking = _Asking.nothing;
        });
      }
    }
  }

  void _save(PayDraft draft) {
    final existing = widget.existing;
    _run(
      () => existing == null
          ? ref.read(paydayActionsProvider).receive(draft)
          : ref
                .read(transactionActionsProvider)
                .edit(existing.id, draft.transaction),
      existing == null ? PaySheet.receivedMessage : 'Saved changes',
    );
  }

  String get _title => _editing
      ? 'Edit pay'
      : widget.payday != null
      ? 'Receive pay'
      : 'Add income';

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(paydayViewProvider).value;
    final dates = ref.watch(logDatesProvider);
    final source =
        widget.payday?.source ??
        widget.source ??
        view?.schedule.sourceById(widget.existing!.incomeSourceId);
    if (view == null || dates == null || source == null) {
      // The shell keeps them loaded, so this never shows.
      return const SizedBox.shrink();
    }
    _start(view, source);

    final receivedOn = _receivedOn(dates.today);
    final chosen = _account(view, source);
    final account = view.accountById(chosen?.id);
    // Only when this save would put the money into the account.
    final asksIncludes =
        account != null &&
        account.id != widget.existing?.accountId &&
        view.mayAlreadyInclude(account, receivedOn);
    final includes = asksIncludes && _includes?.accountId == account.id
        ? _includes!.yes
        : null;
    final decided = chosen != null && (!asksIncludes || includes != null);

    final amount = _amount;
    final draft = amount == null
        ? null
        : PayDraft(
            incomeSourceId: source.id,
            payday: _payday,
            amount: amount,
            occurredOn: receivedOn,
            accountId: includes ?? false ? null : chosen?.id,
            note: _note,
          );
    final error = draft == null
        ? TransactionValidationError.amountNotPositive
        : TransactionActions.check(
            draft.transaction,
            category: null,
            account: view.accountById(draft.accountId),
            today: dates.today,
            keepAccountId: widget.existing?.accountId,
          );
    return AppSheetBody(
      title: _title,
      footer: switch (_asking) {
        _Asking.nothing => _saveFooter(decided && error == null ? draft : null),
        _Asking.skip => _question(
          message: PaySheet.skipQuestion,
          label: 'Skip',
          onYes: () => _run(
            () => ref
                .read(paydayActionsProvider)
                .skip(source.id, widget.payday!.date),
            'Skipped',
          ),
        ),
        _Asking.delete => _question(
          message: _deleteQuestion(view),
          label: 'Delete',
          icon: AppIcons.trash,
          onYes: () => _run(
            () => ref
                .read(transactionActionsProvider)
                .delete(widget.existing!.id),
            'Deleted',
          ),
        ),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.header == null) ...[
            Text(
              [
                source.name,
                if (_payday case final day?) 'Payday ${DateFormatter.day(day)}',
              ].join(' · '),
              style: context.textStyles.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _amountField(view, source),
          if (widget.header case final header?) ...[
            const SizedBox(height: AppSpacing.lg),
            header,
            if (source.paydays.isSet) ...[
              const SizedBox(height: AppSpacing.lg),
              _paydayPicker(view, source),
            ],
          ],
          ..._accountFields(view, source, chosen, asksIncludes, includes),
          const SizedBox(height: AppSpacing.lg),
          DateField(
            label: 'Date received',
            value: receivedOn,
            firstDate: dates.earliest,
            lastDate: dates.today,
            errorText: error == TransactionValidationError.futureDate
                ? TransactionSheet.messageFor(error!)
                : null,
            onChanged: (date) => _changed(() => _date = date),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Note (optional)',
            value: widget.existing?.note ?? widget.typed?.note ?? '',
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            validator: (text) =>
                text.trim().length > TransactionValidator.maxNoteLength
                ? TransactionSheet.messageFor(
                    TransactionValidationError.noteTooLong,
                  )
                : null,
            onChanged: (text) => _changed(() => _note = text),
          ),
        ],
      ),
    );
  }

  Widget _amountField(PaydayView view, IncomeSource source) {
    final expected = _payday == null ? null : _expected(view, source);
    final amount = _amount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AmountField(
          label: 'Amount',
          large: true,
          currencySymbol: view.formatter.symbol,
          value: _startAmount,
          validator: (amount) => amount == null || !amount.isPositive
              ? TransactionSheet.messageFor(
                  TransactionValidationError.amountNotPositive,
                )
              : null,
          onChanged: (amount) {
            if (amount != _amount) {
              _changed(() {
                _amount = amount;
                _typedAmount = true;
              });
            }
          },
        ),
        if (expected != null &&
            amount != null &&
            amount.isPositive &&
            amount != expected) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            PaySheet.budgetNote(view.formatter.format(expected)),
            style: context.textStyles.bodySmall,
          ),
        ],
      ],
    );
  }

  Widget _paydayPicker(PaydayView view, IncomeSource source) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('Payday', style: context.textStyles.label),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final choice in view.schedule.choicesFor(source))
            AppChoiceChip(
              label: DateFormatter.day(choice.date),
              selected: choice.date == _payday,
              onSelected: () => _pickPayday(view, source, choice.date),
            ),
        ],
      ),
    ],
  );

  List<Widget> _accountFields(
    PaydayView view,
    IncomeSource source,
    ({String? id})? chosen,
    bool asksIncludes,
    bool? includes,
  ) {
    final choices = view.accountChoices(keep: widget.existing?.accountId);
    if (choices.isEmpty) {
      return const [];
    }
    final account = view.accountById(chosen?.id);
    return [
      const SizedBox(height: AppSpacing.lg),
      AccountPicker(
        label: TransactionSheet.goesToLabel,
        choices: choices,
        selectedId: chosen?.id,
        undecided: chosen == null,
        message: chosen == null ? PaySheet.chooseAccount : null,
        onSelected: (id) => setState(() => _pickedAccount = (id: id)),
        onNone: () => setState(() => _pickedAccount = (id: null)),
      ),
      if (asksIncludes && account != null) ...[
        const SizedBox(height: AppSpacing.lg),
        Text(
          PaySheet.includesQuestion(account),
          style: context.textStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final yes in [true, false])
              AppChoiceChip(
                label: yes ? 'Yes' : 'No',
                selected: includes == yes,
                onSelected: () => setState(
                  () => _includes = (accountId: account.id, yes: yes),
                ),
              ),
          ],
        ),
        if (includes ?? true) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            includes == null ? PaySheet.chooseAnswer : PaySheet.staysSame,
            style: context.textStyles.bodySmall,
          ),
        ],
      ],
    ];
  }

  String _deleteQuestion(PaydayView view) {
    final existing = widget.existing!;
    final account = view.accountById(existing.accountId);
    return [
      'Delete this pay?',
      if (account != null)
        '${view.formatter.format(existing.amount)} leaves ${account.name}.',
      if (view.schedule.asksAgainWithout(existing))
        'Home asks about this payday again.'
      else
        "This can't be undone.",
    ].join(' ');
  }

  /// [draft] is null while the form is not valid, which disables Save.
  Widget _saveFooter(PayDraft? draft) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (_failed) ...[
        const WarningBanner(
          message:
              "We couldn't save that. Nothing was changed. Please try again.",
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      AppButton(
        label: 'Save',
        expand: true,
        isLoading: _saving,
        onPressed: draft == null || _saving ? null : () => _save(draft),
      ),
      if (widget.payday != null)
        AppButton(
          label: PaySheet.skipLabel,
          variant: AppButtonVariant.text,
          onPressed: _saving
              ? null
              : () => setState(() => _asking = _Asking.skip),
        ),
      if (_editing)
        AppButton(
          label: 'Delete',
          icon: AppIcons.trash,
          variant: AppButtonVariant.text,
          onPressed: _saving
              ? null
              : () => setState(() => _asking = _Asking.delete),
        ),
    ],
  );

  Widget _question({
    required String message,
    required String label,
    required VoidCallback onYes,
    IconData? icon,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      WarningBanner(tone: WarningBannerTone.warning, message: message),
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
                  : () => setState(() => _asking = _Asking.nothing),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppButton(
              label: label,
              icon: icon,
              expand: true,
              isLoading: _saving,
              onPressed: onYes,
            ),
          ),
        ],
      ),
    ],
  );
}
