import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/money/money_parser.dart';
import 'app_text_field.dart';

/// An editable money input. Shows the currency symbol in front and reports
/// the typed amount as [Money], or null while the text is empty or invalid.
class AmountField extends StatelessWidget {
  const AmountField({
    required this.label,
    required this.currencySymbol,
    required this.onChanged,
    super.key,
    this.value,
    this.validator,
    this.errorText,
    this.helperText,
    this.textInputAction,
    this.large = false,
  });

  /// The headline-sized version, for a form's main amount.
  final bool large;

  final String label;
  final String currencySymbol;
  final ValueChanged<Money?> onChanged;

  /// The saved amount, shown as plain digits such as `700.00` (no
  /// separators, so it is easy to edit). Like [AppTextField.value], it
  /// replaces the text only while the field does not have focus.
  final Money? value;

  /// Checks the typed amount (null while empty or invalid) and returns an
  /// error message, or null. Runs after the user edits the field.
  final String? Function(Money? amount)? validator;
  final String? errorText;
  final String? helperText;
  final TextInputAction? textInputAction;

  /// Digits and commas, then at most one dot and two decimals. Anything
  /// else is refused as it is typed.
  static final RegExp _allowed = RegExp(r'^[\d,]*(\.\d{0,2})?$');

  static String _editableText(Money money) {
    final whole = money.minor ~/ 100;
    final cents = (money.minor % 100).toString().padLeft(2, '0');
    return '$whole.$cents';
  }

  @override
  Widget build(BuildContext context) {
    final saved = value;
    final check = validator;
    return AppTextField(
      label: label,
      value: saved == null ? '' : _editableText(saved),
      prefixText: MoneyFormatter.prefixFor(currencySymbol),
      hintText: '0.00',
      validator: check == null
          ? null
          : (text) => check(MoneyParser.tryParse(text)),
      errorText: errorText,
      helperText: helperText,
      textInputAction: textInputAction,
      large: large,
      shrinkToFit: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        TextInputFormatter.withFunction(
          (oldValue, newValue) =>
              _allowed.hasMatch(newValue.text) ? newValue : oldValue,
        ),
      ],
      onChanged: (text) => onChanged(MoneyParser.tryParse(text)),
    );
  }
}
