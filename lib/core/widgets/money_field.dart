import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        // Keeps the ₱ or % visible even when the field is empty.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: label,
        prefixText: '₱ ',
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
