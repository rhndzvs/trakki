import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/category.dart';
import '../../../../domain/models/transaction.dart';
import '../../../../domain/usecases/transaction_actions.dart';
import '../../../../domain/validators/transaction_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_choice_chip.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/date_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../providers/transaction_providers.dart';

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
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => TransactionSheet(existing: existing),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String noCategoriesMessage =
      'No categories to spend from yet. You will be able to add categories '
      'in Settings soon.';

  /// The friendly message for a broken rule, shown under its field.
  static String messageFor(TransactionValidationError error) => switch (error) {
    TransactionValidationError.amountNotPositive =>
      'Enter an amount greater than 0.',
    TransactionValidationError.expenseNeedsCategory => 'Choose a category.',
    TransactionValidationError.incomeHasCategory => 'Income has no category.',
    TransactionValidationError.categoryNotFound ||
    TransactionValidationError.rateQuantityCategory ||
    TransactionValidationError.archivedCategory => 'Choose another category.',
    TransactionValidationError.futureDate => 'Pick today or an earlier day.',
    TransactionValidationError.noteTooLong =>
      'Keep the note to ${TransactionValidator.maxNoteLength} '
          'characters or fewer.',
  };

  @override
  ConsumerState<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends ConsumerState<TransactionSheet> {
  late TransactionType _type = widget.existing?.type ?? TransactionType.expense;
  late Money? _amount = widget.existing?.amount;
  late String? _categoryId = widget.existing?.categoryId;

  /// Null means today.
  late DateTime? _date = widget.existing?.occurredOn;
  late String _note = widget.existing?.note ?? '';

  bool _saving = false;
  bool _failed = false;
  bool _confirmingDelete = false;

  bool get _editing => widget.existing != null;
  bool get _isIncome => _type == TransactionType.income;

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
      today: data.today,
      keepCategoryId: widget.existing?.categoryId,
    );
  }

  String _title(TransactionFormData data) {
    final verb = _editing ? 'Edit' : 'Add';
    if (_isIncome) {
      return '$verb income';
    }
    final kind = data.categoryById(_categoryId)?.kind;
    if (kind == CategoryKind.savings) {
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
        Navigator.of(context).pop(done);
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
    final error = _error(data);
    final draft = _draft(data);
    return AppSheetBody(
      title: _title(data),
      footer: _footer(error == null ? draft : null),
      child: _form(data, error),
    );
  }

  Widget _form(TransactionFormData data, TransactionValidationError? error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AmountField(
          label: 'Amount',
          large: true,
          currencySymbol: data.currencySymbol,
          value: widget.existing?.amount,
          validator: (amount) => amount == null || !amount.isPositive
              ? TransactionSheet.messageFor(
                  TransactionValidationError.amountNotPositive,
                )
              : null,
          onChanged: (amount) => setState(() => _amount = amount),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppSegmentedControl<TransactionType>(
          segments: const [
            AppSegment(value: TransactionType.expense, label: 'Expense'),
            AppSegment(value: TransactionType.income, label: 'Income'),
          ],
          selected: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        if (!_isIncome) ...[
          const SizedBox(height: AppSpacing.lg),
          _CategoryPicker(
            choices: data.choices(keep: widget.existing?.categoryId),
            selectedId: _categoryId,
            onSelected: (id) => setState(() => _categoryId = id),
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
          value: widget.existing?.note ?? '',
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
        const Text('Category', style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final category in choices)
              AppChoiceChip(
                label: category.name,
                selected: category.id == selectedId,
                leading: AppIcon(
                  AppIcons.forCategoryKey(category.iconKey),
                  size: AppIconSize.inline,
                  color: CategoryColors.fromKey(category.colorKey),
                ),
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
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
