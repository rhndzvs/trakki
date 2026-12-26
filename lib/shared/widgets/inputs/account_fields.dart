import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../domain/validators/account_validator.dart';
import '../display/app_icons.dart';
import 'amount_field.dart';
import 'app_text_field.dart';
import 'calculated_field.dart';
import 'icon_picker.dart';

/// The name, amount, and icon of an account, for the sheets that add or edit
/// one. Shows errors by the rules of `AccountValidator`; the sheet decides
/// whether it can be saved.
class AccountFields extends StatelessWidget {
  const AccountFields({
    required this.name,
    required this.amount,
    required this.iconKey,
    required this.formatter,
    required this.onNameChanged,
    required this.onAmountChanged,
    required this.onIconChanged,
    super.key,
    this.amountNote,
  });

  /// What the name field starts with.
  final String name;

  /// What the amount field starts with. Null leaves it empty. One below zero
  /// cannot be typed, so it is shown above an empty field.
  final Money? amount;
  final String iconKey;
  final MoneyFormatter formatter;
  final ValueChanged<String> onNameChanged;

  /// Called with null while the amount is empty or invalid.
  final ValueChanged<Money?> onAmountChanged;
  final ValueChanged<String> onIconChanged;

  /// Shown under the amount.
  final String? amountNote;

  static String messageFor(AccountValidationError error) => switch (error) {
    AccountValidationError.nameEmpty => 'Enter a name.',
    AccountValidationError.nameTooLong =>
      'Keep the name to ${AccountValidator.maxNameLength} characters or fewer.',
    AccountValidationError.unknownIcon => 'Choose another icon.',
    AccountValidationError.amountInvalid => 'Enter an amount of 0 or more.',
  };

  static String? _message(AccountValidationError? error) =>
      error == null ? null : messageFor(error);

  @override
  Widget build(BuildContext context) {
    final now = amount;
    final belowZero = now != null && now.isNegative;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          label: 'Name',
          value: name,
          textCapitalization: TextCapitalization.sentences,
          validator: (text) => _message(AccountValidator.name(text)),
          onChanged: onNameChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (belowZero) ...[
          CalculatedField(
            label: 'Amount now',
            value: now,
            formatter: formatter,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AmountField(
          label: belowZero ? 'New amount' : 'Amount',
          currencySymbol: formatter.symbol,
          value: belowZero ? null : now,
          validator: (amount) => _message(AccountValidator.amount(amount)),
          onChanged: onAmountChanged,
        ),
        if (amountNote case final note?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(note, style: context.textStyles.bodySmall),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text('Icon', style: context.textStyles.label),
        const SizedBox(height: AppSpacing.xs),
        IconPicker(
          icons: AppIcons.accountByKey,
          selected: iconKey,
          onChanged: onIconChanged,
        ),
      ],
    );
  }
}
