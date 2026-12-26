import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/transaction.dart';
import '../../../../domain/usecases/transaction_actions.dart';
import '../../../../domain/validators/transaction_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/account_picker.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_choice_chip.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/date_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../providers/transaction_providers.dart';
import 'pay_sheet.dart';

/// Adds a transaction, or edits one ([existing]) with a way to delete it.
///
/// Every rule is checked by `TransactionActions` (the same check runs
/// before writing), so Save is enabled only when the transaction can be
/// saved, and nothing invalid is ever written. The form keeps its own
/// state: fields start from [existing] once, and saved data streaming in
/// never overwrites what the user is typing.
class TransactionSheet extends ConsumerStatefulWidget {
  const TransactionSheet({super.key, this.existing});

  final Transaction? existing;

  /// Opens the sheet, then confirms what happened with a snackbar.
  static Future<void> open(
    BuildContext context, {
    Transaction? existing,
  }) async {
    if (existing != null && existing.isPay) {
      return PaySheet.open(context, existing: existing);
    }
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => TransactionSheet(existing: existing),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String paidFromLabel = 'Paid from';
  static const String goesToLabel = 'Goes to';

  static const String sourceLabel = 'Where is it from?';
  static const String otherSource = 'Something else';
  static const String chooseSource =
      'Choose one, so your pay never counts twice.';

  /// An edited expense cannot become pay, because it settles no payday.
  static const String isItPayNote =
      'Is this your pay? Delete it, then add it again with + and pick its '
      "source, so it isn't counted twice.";

  static const String noCategoriesMessage =
      'No categories to spend from yet. Add one in Settings.';

  /// The friendly message for a broken rule, shown under its field.
  static String messageFor(TransactionValidationError error) => switch (error) {
    TransactionValidationError.amountNotPositive =>
      'Enter an amount greater than 0.',
    TransactionValidationError.expenseNeedsCategory => 'Choose a category.',
    TransactionValidationError.incomeHasCategory => 'Income has no category.',
    TransactionValidationError.categoryNotFound ||
    TransactionValidationError.archivedCategory => 'Choose another category.',
    TransactionValidationError.accountNotFound ||
    TransactionValidationError.archivedAccount => 'Choose another account.',
    TransactionValidationError.savingsHasAccount => 'Savings has no account.',
    TransactionValidationError.futureDate => 'Pick today or an earlier day.',
    TransactionValidationError.noteTooLong =>
      'Keep the note to ${TransactionValidator.maxNoteLength} '
          'characters or fewer.',
    TransactionValidationError.notAPayday => 'Choose another payday.',
    TransactionValidationError.alreadyReceived =>
      'This pay was already received.',
    TransactionValidationError.payIsIncome => 'Pay is always income.',
  };

  @override
  ConsumerState<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends ConsumerState<TransactionSheet> {
  late TransactionType _type = widget.existing?.type ?? TransactionType.expense;
  late Money? _amount = widget.existing?.amount;

  /// Where new income comes from, with a null id for "Something else". Null
  /// until the user tells.
  ({String? id})? _source;

  /// What the amount and note fields start from. Changes only when another
  /// source is picked, so it never overwrites what the user is typing.
  late Money? _startAmount = widget.existing?.amount;
  late String _startNote = widget.existing?.note ?? '';
  late String? _categoryId = widget.existing?.categoryId;

  /// The account the user tapped, with a null id for "None". Null until they
  /// tap one.
  ({String? id})? _pickedAccount;

  /// Null means today.
  late DateTime? _date = widget.existing?.occurredOn;
  late String _note = widget.existing?.note ?? '';

  bool _saving = false;
  bool _failed = false;
  bool _confirmingDelete = false;

  bool get _editing => widget.existing != null;
  bool get _isIncome => _type == TransactionType.income;

  /// New income has to say whether it is pay: pay from a source is already
  /// in the budget, so logging it as other income would count it twice.
  bool _asksSource(TransactionFormData data) =>
      _isIncome && !_editing && data.paySources.isNotEmpty;

  IncomeSource? _paySource(TransactionFormData data) {
    for (final s in data.paySources) {
      if (_asksSource(data) && s.id == _source?.id) {
        return s;
      }
    }
    return null;
  }

  void _pickSource(String? id) => _restartFields(() => _source = (id: id));

  /// The fields are built again, so they start from what was typed so far.
  void _restartFields(VoidCallback change) => setState(() {
    change();
    _startAmount = _amount;
    _startNote = _note;
  });

  /// A savings deposit stays in the user's Balance, so it has no account.
  bool _isSavings(TransactionFormData data) =>
      !_isIncome &&
      data.categoryById(_categoryId)?.kind == CategoryKind.savings;

  /// What the user picked, else the edited transaction's own account (or
  /// none), else the last one used.
  String? _accountId(TransactionFormData data) {
    if (_isSavings(data)) {
      return null;
    }
    final picked = _pickedAccount;
    if (picked != null) {
      return picked.id;
    }
    return _editing ? widget.existing!.accountId : data.lastUsedAccountId;
  }

  TransactionDraft? _draft(TransactionFormData data) {
    final amount = _amount;
    if (amount == null) {
      return null;
    }
    return TransactionDraft(
      type: _type,
      amount: amount,
      occurredOn: _date ?? data.today,
      categoryId: _isIncome ? null : _categoryId,
      accountId: _accountId(data),
      note: _note,
    );
  }

  TransactionValidationError? _error(TransactionFormData data) {
    final draft = _draft(data);
    if (draft == null) {
      return TransactionValidationError.amountNotPositive;
    }
    return TransactionActions.check(
      draft,
      category: data.categoryById(draft.categoryId),
      account: data.accountById(draft.accountId),
      today: data.today,
      keepCategoryId: widget.existing?.categoryId,
      keepAccountId: widget.existing?.accountId,
    );
  }

  String _title(TransactionFormData data) {
    final verb = _editing ? 'Edit' : 'Add';
    if (_isIncome) {
      return '$verb income';
    }
    if (_isSavings(data)) {
      return _editing ? 'Edit savings deposit' : 'Add to savings';
    }
    return '$verb expense';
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
      debugPrint('Saving the transaction failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
          _confirmingDelete = false;
        });
      }
    }
  }

  void _save(TransactionDraft draft) {
    final actions = ref.read(transactionActionsProvider);
    final existing = widget.existing;
    _run(
      () => existing == null
          ? actions.add(draft)
          : actions.edit(existing.id, draft),
      existing == null ? 'Added' : 'Saved changes',
    );
  }

  void _delete() => _run(
    () => ref.read(transactionActionsProvider).delete(widget.existing!.id),
    'Deleted',
  );

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(transactionFormProvider);
    final data = form.value;
    if (data == null) {
      return AppSheetBody(
        title: _editing ? 'Edit transaction' : 'Add transaction',
        child: form.hasError
            ? const EmptyState(
                icon: AppIcons.warning,
                message: "We couldn't load your categories. Please try again.",
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final source = _paySource(data);
    if (source != null) {
      return PaySheet.add(
        key: ValueKey(source.id),
        source: source,
        typed: (amount: _startAmount, date: _date, note: _startNote),
        onTyped: (typed) {
          _amount = typed.amount;
          _date = typed.date;
          _note = typed.note;
        },
        header: _typeAndSource(data),
      );
    }
    final error = _error(data);
    final draft = _draft(data);
    final undecided = _asksSource(data) && _source == null;
    return AppSheetBody(
      title: _title(data),
      footer: _footer(error == null && !undecided ? draft : null),
      child: _form(data, error),
    );
  }

  /// Expense or Income, then, for new income, where it is from.
  Widget _typeAndSource(TransactionFormData data) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      AppSegmentedControl<TransactionType>(
        segments: const [
          AppSegment(value: TransactionType.expense, label: 'Expense'),
          AppSegment(value: TransactionType.income, label: 'Income'),
        ],
        selected: _type,
        onChanged: (type) => _restartFields(() => _type = type),
      ),
      if (_asksSource(data)) ...[
        const SizedBox(height: AppSpacing.lg),
        _SourcePicker(
          sources: data.paySources,
          picked: _source,
          onPicked: _pickSource,
        ),
      ],
      if (_isIncome &&
          widget.existing?.type == TransactionType.expense &&
          data.paySources.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        const WarningBanner(
          tone: WarningBannerTone.warning,
          message: TransactionSheet.isItPayNote,
        ),
      ],
    ],
  );

  Widget _form(TransactionFormData data, TransactionValidationError? error) {
    final accounts = data.accountChoices(keep: widget.existing?.accountId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AmountField(
          label: 'Amount',
          large: true,
          currencySymbol: data.currencySymbol,
          value: _startAmount,
          validator: (amount) => amount == null || !amount.isPositive
              ? TransactionSheet.messageFor(
                  TransactionValidationError.amountNotPositive,
                )
              : null,
          onChanged: (amount) => setState(() => _amount = amount),
        ),
        const SizedBox(height: AppSpacing.lg),
        _typeAndSource(data),
        if (!_isIncome) ...[
          const SizedBox(height: AppSpacing.lg),
          _CategoryPicker(
            choices: data.choices(keep: widget.existing?.categoryId),
            selectedId: _categoryId,
            onSelected: (id) => setState(() => _categoryId = id),
          ),
        ],
        if (accounts.isNotEmpty && !_isSavings(data)) ...[
          const SizedBox(height: AppSpacing.lg),
          AccountPicker(
            label: _isIncome
                ? TransactionSheet.goesToLabel
                : TransactionSheet.paidFromLabel,
            choices: accounts,
            selectedId: _accountId(data),
            onSelected: (id) => setState(() => _pickedAccount = (id: id)),
            // The transaction moves no account.
            onNone: () => setState(() => _pickedAccount = (id: null)),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        DateField(
          label: 'Date',
          value: _date ?? data.today,
          firstDate: data.earliest,
          lastDate: data.today,
          errorText: error == TransactionValidationError.futureDate
              ? TransactionSheet.messageFor(error!)
              : null,
          onChanged: (date) => setState(() => _date = date),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: 'Note (optional)',
          value: _startNote,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          validator: (text) =>
              text.trim().length > TransactionValidator.maxNoteLength
              ? TransactionSheet.messageFor(
                  TransactionValidationError.noteTooLong,
                )
              : null,
          onChanged: (text) => setState(() => _note = text),
        ),
      ],
    );
  }

  /// [draft] is null while the form is not valid, which disables Save.
  Widget _footer(TransactionDraft? draft) {
    if (_confirmingDelete) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const WarningBanner(
            tone: WarningBannerTone.warning,
            message: "Delete this transaction? This can't be undone.",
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
                      : () => setState(() => _confirmingDelete = false),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Delete',
                  icon: AppIcons.trash,
                  expand: true,
                  isLoading: _saving,
                  onPressed: _delete,
                ),
              ),
            ],
          ),
        ],
      );
    }
    final ready = draft;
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
          onPressed: ready == null || _saving ? null : () => _save(ready),
        ),
        if (_editing)
          AppButton(
            label: 'Delete',
            icon: AppIcons.trash,
            variant: AppButtonVariant.text,
            onPressed: _saving
                ? null
                : () => setState(() => _confirmingDelete = true),
          ),
      ],
    );
  }
}

/// Where new income is from: one chip per income source, then "Something
/// else". None is selected until the user picks one.
class _SourcePicker extends StatelessWidget {
  const _SourcePicker({
    required this.sources,
    required this.picked,
    required this.onPicked,
  });

  final List<IncomeSource> sources;
  final ({String? id})? picked;
  final ValueChanged<String?> onPicked;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(TransactionSheet.sourceLabel, style: context.textStyles.label),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final source in sources)
            AppChoiceChip(
              label: source.name,
              selected: picked != null && picked!.id == source.id,
              icon: AppIcons.coins,
              iconColor: context.colors.accent,
              onSelected: () => onPicked(source.id),
            ),
          AppChoiceChip(
            label: TransactionSheet.otherSource,
            selected: picked != null && picked!.id == null,
            onSelected: () => onPicked(null),
          ),
        ],
      ),
      if (picked == null) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          TransactionSheet.chooseSource,
          style: context.textStyles.bodySmall,
        ),
      ],
    ],
  );
}

/// The category chips for an expense, or a message when there are none.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.choices,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Category> choices;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (choices.isEmpty) {
      return const EmptyState(message: TransactionSheet.noCategoriesMessage);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Category', style: context.textStyles.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final category in choices)
              AppChoiceChip(
                label: category.name,
                selected: category.id == selectedId,
                icon: AppIcons.forCategoryKey(category.iconKey),
                iconColor: context.colors.category(category.colorKey),
                onSelected: () => onSelected(category.id),
              ),
          ],
        ),
        if (selectedId == null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            TransactionSheet.messageFor(
              TransactionValidationError.expenseNeedsCategory,
            ),
            style: context.textStyles.bodySmall,
          ),
        ],
      ],
    );
  }
}
