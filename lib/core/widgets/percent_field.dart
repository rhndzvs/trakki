import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Editable percentage: `%` suffix, numeric keyboard.
class PercentField extends StatelessWidget {
  const PercentField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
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
        suffixText: '%',
        errorMaxLines: 3,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      onChanged: onChanged,
    );
  }
}
