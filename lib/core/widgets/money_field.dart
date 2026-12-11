import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';

/// Editable peso amount: `₱` prefix, numeric keyboard.
///
/// A minus sign is let through on purpose, so the validator can say
/// "Amounts can't be negative." instead of the sign silently vanishing.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.validator,
    this.onChanged,
    this.large = false,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;

  /// Shows the amount and its `₱` at about 32 px, for a screen that asks
  /// only for this one amount.
  final bool large;

  /// Focuses the field when it appears, which opens the number keyboard.
  final bool autofocus;

  static const _largeStyle = TextStyle(
    fontFamily: AppTextStyles.fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final prefixStyle = large
        ? _largeStyle.copyWith(color: Theme.of(context).colorScheme.primary)
        : null;
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      style: large ? _largeStyle : null,
      decoration: InputDecoration(
        // Keeps the ₱ or % visible even when the field is empty.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: label,
        prefixText: '₱ ',
        prefixStyle: prefixStyle,
        helperText: helper,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'))],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      onChanged: onChanged,
    );
  }
}
