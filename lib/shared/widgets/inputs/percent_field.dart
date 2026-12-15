import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/percent_parser.dart';
import 'app_text_field.dart';

/// An editable percent input (DESIGN.md section 6). Reports basis points
/// (30% = 3000), up to two decimals, or null while the text is empty or
/// not a percent from 0 to 100.
///
/// Like [AppTextField.value], [value] replaces the text only while the
/// field does not have focus.
class PercentField extends StatelessWidget {
  const PercentField({
    required this.label,
    required this.onChanged,
    super.key,
    this.value,
    this.helperText,
    this.errorText,
    this.textInputAction,
  });

  final String label;
  final ValueChanged<int?> onChanged;

  /// The saved basis points, shown as `30`, `30.5`, or `30.25`.
  final int? value;
  final String? helperText;

  /// Overrides the built-in range error.
  final String? errorText;
  final TextInputAction? textInputAction;

  /// Digits, then at most one dot and two decimals. Anything else is
  /// refused as it is typed.
  static final RegExp _allowed = RegExp(r'^\d{0,3}(\.\d{0,2})?$');

  static String? _validate(String text) => PercentParser.tryParse(text) == null
      ? 'Enter a percent from 0 to 100.'
      : null;

  @override
  Widget build(BuildContext context) {
    final saved = value;
    return AppTextField(
      label: label,
      value: saved == null ? '' : PercentParser.format(saved),
      suffixText: '%',
      hintText: '0',
      helperText: helperText,
      errorText: errorText,
      textInputAction: textInputAction,
      validator: _validate,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        TextInputFormatter.withFunction(
          (oldValue, newValue) =>
              _allowed.hasMatch(newValue.text) ? newValue : oldValue,
        ),
      ],
      onChanged: (text) => onChanged(PercentParser.tryParse(text)),
    );
  }
}
