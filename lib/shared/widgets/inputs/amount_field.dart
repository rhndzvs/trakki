import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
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
    this.initialValue,
    this.errorText,
    this.helperText,
    this.textInputAction,
  });

  final String label;
  final String currencySymbol;
  final ValueChanged<Money?> onChanged;

  /// Shown as plain digits, for example `700.00`, without separators so it
  /// is easy to edit.
  final Money? initialValue;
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
    final initial = initialValue;
    return AppTextField(
      label: label,
      initialValue: initial == null ? '' : _editableText(initial),
      prefixText: currencySymbol,
      hintText: '0.00',
      errorText: errorText,
      helperText: helperText,
      textInputAction: textInputAction,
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
