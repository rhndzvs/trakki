import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/account_balances.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/validators/account_validator.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/inputs/icon_picker.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';
import '../providers/account_providers.dart';

/// Adds an account, or renames and corrects one ([existing]) with a way to
/// archive it.
///
/// Every rule comes from `AccountValidator`, which also runs before writing,
/// so Save is enabled only when the save can succeed. The form starts from
/// [existing] once, so data streaming in never overwrites what is typed.
class AccountSheet extends ConsumerStatefulWidget {
  const AccountSheet({super.key, this.existing});

  final AccountBalance? existing;

  static Future<void> open(
    BuildContext context, {
    AccountBalance? existing,
  }) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => AccountSheet(existing: existing),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  static const String correctionNote =
      'Changing the amount is not income or an expense.';

  static String messageFor(AccountValidationError error) => switch (error) {
    AccountValidationError.nameEmpty => 'Enter a name.',
    AccountValidationError.nameTooLong =>
      'Keep the name to ${AccountValidator.maxNameLength} characters or fewer.',
    AccountValidationError.unknownIcon => 'Choose another icon.',
    AccountValidationError.amountInvalid => 'Enter an amount of 0 or more.',
  };

  static String archiveQuestion(
    AccountBalance account,
    MoneyFormatter formatter,
  ) {
    final money = account.amount.isZero
        ? ''
        : 'Its ${formatter.format(account.amount)} leaves your Balance. ';
    return 'Archive ${account.account.name}? ${money}Restoring brings it back.';
  }

  @override
  ConsumerState<AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends ConsumerState<AccountSheet> {
  late String _name = widget.existing?.account.name ?? '';
  late String _iconKey =
      widget.existing?.account.iconKey ?? AccountIconKeys.wallet;
  Money? _amount;

  /// Whether the user changed the amount. An untouched one is not saved:
  /// an account below zero has an amount that cannot be typed.
  bool _amountEdited = false;

  bool _saving = false;
  bool _failed = false;
  bool _confirmingArchive = false;

  bool get _editing => widget.existing != null;

  bool get _isValid =>
      AccountValidator.name(_name) == null &&
      (_editing && !_amountEdited || AccountValidator.amount(_amount) == null);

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
      debugPrint('Saving the account failed: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
          _confirmingArchive = false;
        });
      }
    }
  }

  void _save() {
    final actions = ref.read(accountActionsProvider);
    final existing = widget.existing;
    _run(
      () => existing == null
          ? actions.add(name: _name, iconKey: _iconKey, amount: _amount)
          : actions.edit(
              existing.account.id,
              name: _name,
              iconKey: _iconKey,
              newAmount: _amountEdited ? _amount : null,
            ),
      existing == null ? 'Account added' : 'Saved changes',
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = ref.watch(
      accountsViewProvider.select((v) => v.value?.formatter),
    );
    if (formatter == null) {
      return const SizedBox.shrink();
    }
    return AppSheetBody(
      title: _editing ? 'Edit account' : 'Add account',
      footer: _confirmingArchive ? _archiveFooter(formatter) : _saveFooter(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            label: 'Name',
            value: widget.existing?.account.name ?? '',
            textCapitalization: TextCapitalization.sentences,
            validator: (text) {
              final error = AccountValidator.name(text);
              return error == null ? null : AccountSheet.messageFor(error);
            },
            onChanged: (text) => setState(() => _name = text),
          ),
          const SizedBox(height: AppSpacing.lg),
          ..._amountFields(formatter),
          const SizedBox(height: AppSpacing.lg),
          Text('Icon', style: context.textStyles.label),
          const SizedBox(height: AppSpacing.xs),
          IconPicker(
            icons: AppIcons.accountByKey,
            selected: _iconKey,
            onChanged: (key) => setState(() => _iconKey = key),
          ),
        ],
      ),
    );
  }

  List<Widget> _amountFields(MoneyFormatter formatter) {
    final now = widget.existing?.amount;
    final belowZero = now != null && now.isNegative;
    return [
      // It cannot be typed, so the field below starts empty.
      if (belowZero) ...[
        CalculatedField(label: 'Amount now', value: now, formatter: formatter),
        const SizedBox(height: AppSpacing.lg),
      ],
      AmountField(
        label: belowZero ? 'New amount' : 'Amount',
        currencySymbol: formatter.symbol,
        value: belowZero ? null : now,
        validator: (amount) {
          final error = AccountValidator.amount(amount);
          return error == null ? null : AccountSheet.messageFor(error);
        },
        onChanged: (amount) => setState(() {
          _amount = amount;
          _amountEdited = true;
        }),
      ),
      if (_editing) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(AccountSheet.correctionNote, style: context.textStyles.bodySmall),
      ],
    ];
  }

  Widget _archiveFooter(MoneyFormatter formatter) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      WarningBanner(
        tone: WarningBannerTone.warning,
        message: AccountSheet.archiveQuestion(widget.existing!, formatter),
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
                    .read(accountActionsProvider)
                    .archive(widget.existing!.account.id),
                'Archived',
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _saveFooter() => Column(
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
        onPressed: _isValid && !_saving ? _save : null,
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
