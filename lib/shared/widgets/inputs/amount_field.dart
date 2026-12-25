import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/money/money_parser.dart';
import 'amount_input_formatter.dart';
import 'app_text_field.dart';

/// An editable money input. Always shows the currency symbol in front and
/// reports the typed amount as [Money], or null while the text is empty or
/// invalid.
///
/// Commas come while typing, and two decimals when the field loses focus:
/// `12345` becomes `12,345.00`.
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

  /// The saved amount, shown as `1,760.00`. Like [AppTextField.value], it
  /// replaces the text only while the field does not have focus.
  final Money? value;

  /// Checks the typed amount (null while empty or invalid) and returns an
  /// error message, or null. Runs after the user edits the field.
  final String? Function(Money? amount)? validator;
  final String? errorText;
  final String? helperText;
  final TextInputAction? textInputAction;

  /// Text that is not an amount stays as typed, next to its error.
  static String _finish(String text) {
    final amount = MoneyParser.tryParse(text);
    return amount == null ? text : MoneyFormatter.grouped(amount);
  }

  @override
  Widget build(BuildContext context) {
    final saved = value;
    final check = validator;
    return AppTextField(
      label: label,
      value: saved == null ? '' : MoneyFormatter.grouped(saved),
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
      inputFormatters: const [AmountInputFormatter()],
      formatOnBlur: _finish,
      onChanged: (text) => onChanged(MoneyParser.tryParse(text)),
    );
  }
}
