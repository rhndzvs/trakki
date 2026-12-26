import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/transfer_preview.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/transfer.dart';
import '../../../../domain/usecases/transfer_actions.dart';
import '../../../../domain/validators/transfer_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/account_picker.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/date_field.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../../../shell/presentation/providers/period_providers.dart';
import '../providers/account_providers.dart';

/// Moves money between two accounts, or edits a transfer ([existing]) with a
/// way to delete it.
///
/// `TransferActions` checks the same rules before writing, so Save is enabled
/// only when the save can succeed. The form starts from [existing] once, so
/// data streaming in never overwrites what the user chose.
class TransferSheet extends ConsumerStatefulWidget {
  const TransferSheet({super.key, this.existing});

  final Transfer? existing;

  static Future<void> open(BuildContext context, {Transfer? existing}) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => TransferSheet(existing: existing),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String fromLabel = 'From';
  static const String toLabel = 'To';
  static const String deleteQuestion =
      "Delete this transfer? This can't be undone.";

  static String messageFor(TransferValidationError error) => switch (error) {
    TransferValidationError.amountNotPositive =>
      'Enter an amount greater than 0.',
    TransferValidationError.accountMissing => 'Choose an account.',
    TransferValidationError.sameAccount ||
    TransferValidationError.accountNotFound ||
    TransferValidationError.archivedAccount => 'Choose another account.',
    TransferValidationError.futureDate => 'Pick today or an earlier day.',
  };

  static String belowZeroMessage(
    AccountAfter after,
    MoneyFormatter formatter,
  ) => '${after.account.name} will go to ${formatter.format(after.amount)}.';

  /// An archived account is not in the Balance, so only the other side counts.
  static String archivedMessage(Account account) =>
      '${account.name} is archived, so changing this changes your Balance.';

  @override
  ConsumerState<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends ConsumerState<TransferSheet> {
  late Money? _amount = widget.existing?.amount;

  /// Null until the user picks one, or for good when editing.
  late String? _pickedFrom = widget.existing?.fromAccountId;
  late String? _pickedTo = widget.existing?.toAccountId;

  /// Null means today.
  late DateTime? _date = widget.existing?.occurredOn;

  bool _saving = false;
  bool _failed = false;
  bool _confirmingDelete = false;

  bool get _editing => widget.existing != null;

  String? _from(AccountsView view) => _pickedFrom ?? view.lastUsedId;

  /// With only two accounts there is one possible answer.
  String? _to(AccountsView view) {
    if (_pickedTo != null) {
      return _pickedTo;
    }
    final others = [
      for (final a in _choices(view))
        if (a.id != _from(view)) a.id,
    ];
    return others.length == 1 ? others.single : null;
  }

  /// Active accounts, plus the ones the edited transfer already has.
  List<Account> _choices(AccountsView view) => [
    for (final b in view.balances.all)
      if (!b.account.archived ||
          b.account.id == widget.existing?.fromAccountId ||
          b.account.id == widget.existing?.toAccountId)
        b.account,
  ];

  void _pickFrom(AccountsView view, String id) {
    final (from, to) = (_from(view), _to(view));
    setState(() {
      _pickedFrom = id;
      // Picking the To account swaps the two.
      _pickedTo = id == to ? from : to;
    });
  }

  static Account? _find(AccountsView view, String? id) {
    for (final b in view.balances.all) {
      if (b.account.id == id) {
        return b.account;
      }
    }
    return null;
  }

  /// The archived account when only one side of the saved transfer, or of the
  /// new one, is archived: then a change moves the Balance.
  Account? _archivedSide(AccountsView view, TransferDraft draft) {
    final existing = widget.existing;
    if (existing == null) {
      return null;
    }
    for (final (from, to) in [
      (existing.fromAccountId, existing.toAccountId),
      (draft.fromId, draft.toId),
    ]) {
      final archived = [
        for (final id in [from, to]) _find(view, id),
      ].nonNulls.where((a) => a.archived).toList();
      if (archived.length == 1) {
        return archived.single;
      }
    }
    return null;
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
      debugPrint('Saving the transfer failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
          _confirmingDelete = false;
        });
      }
    }
  }

  void _save(TransferDraft draft) {
    final actions = ref.read(transferActionsProvider);
    final existing = widget.existing;
    _run(
      () => existing == null
          ? actions.add(draft)
          : actions.edit(existing.id, draft),
      existing == null ? 'Transferred' : 'Saved changes',
    );
  }

  void _delete() => _run(
    () => ref.read(transferActionsProvider).delete(widget.existing!.id),
    'Deleted',
  );

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(accountsViewProvider).value;
    final dates = ref.watch(logDatesProvider);
    if (view == null || dates == null) {
      // The shell keeps both loaded, so this never shows.
      return const SizedBox.shrink();
    }
    final draft = TransferDraft(
      fromId: _from(view),
      toId: _to(view),
      amount: _amount,
      occurredOn: _date ?? dates.today,
    );
    final error = TransferActions.check(
      draft,
      from: _find(view, draft.fromId),
      to: _find(view, draft.toId),
      today: dates.today,
      existing: widget.existing,
    );
    final archived = _archivedSide(view, draft);
    return AppSheetBody(
      title: _editing ? 'Edit transfer' : 'Transfer',
      footer: _confirmingDelete
          ? _deleteFooter(archived)
          : _saveFooter(view, draft, archived, canSave: error == null),
      child: _form(view, dates, draft, error),
    );
  }

  Widget _form(
    AccountsView view,
    LogDates dates,
    TransferDraft draft,
    TransferValidationError? error,
  ) {
    final choices = _choices(view);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AmountField(
          label: 'Amount',
          large: true,
          currencySymbol: view.formatter.symbol,
          value: widget.existing?.amount,
          validator: (amount) => amount == null || !amount.isPositive
              ? TransferSheet.messageFor(
                  TransferValidationError.amountNotPositive,
                )
              : null,
          onChanged: (amount) => setState(() => _amount = amount),
        ),
        const SizedBox(height: AppSpacing.lg),
        AccountPicker(
          label: TransferSheet.fromLabel,
          choices: choices,
          selectedId: draft.fromId,
          onSelected: (id) => _pickFrom(view, id),
        ),
        const SizedBox(height: AppSpacing.lg),
        AccountPicker(
          label: TransferSheet.toLabel,
          choices: [
            for (final a in choices)
              if (a.id != draft.fromId) a,
          ],
          selectedId: draft.toId,
          onSelected: (id) => setState(() => _pickedTo = id),
          message: draft.toId == null
              ? TransferSheet.messageFor(TransferValidationError.accountMissing)
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        DateField(
          label: 'Date',
          value: draft.occurredOn,
          firstDate: dates.earliest,
          lastDate: dates.today,
          errorText: error == TransferValidationError.futureDate
              ? TransferSheet.messageFor(error!)
              : null,
          onChanged: (date) => setState(() => _date = date),
        ),
      ],
    );
  }

  Widget _saveFooter(
    AccountsView view,
    TransferDraft draft,
    Account? archived, {
    required bool canSave,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final after in TransferPreview.belowZero(
        balances: view.balances,
        draft: draft,
        existing: widget.existing,
      )) ...[
        WarningBanner(
          tone: WarningBannerTone.warning,
          message: TransferSheet.belowZeroMessage(after, view.formatter),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      if (archived != null) ...[
        WarningBanner(
          tone: WarningBannerTone.warning,
          message: TransferSheet.archivedMessage(archived),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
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
        onPressed: canSave && !_saving ? () => _save(draft) : null,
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

  Widget _deleteFooter(Account? archived) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      WarningBanner(
        tone: WarningBannerTone.warning,
        message: [
          TransferSheet.deleteQuestion,
          if (archived != null) TransferSheet.archivedMessage(archived),
        ].join(' '),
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
