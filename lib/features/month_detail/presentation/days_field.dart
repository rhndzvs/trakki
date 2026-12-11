import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/messages/validation_messages.dart';
import '../../../domain/plan/plan_domain.dart';

/// Editable whole number of days, from 0 to [max].
class DaysField extends StatelessWidget {
  const DaysField({
    super.key,
    required this.controller,
    required this.label,
    required this.max,
    required this.onValid,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final int max;
  final String? helper;

  /// Called with each valid value as the user types.
  final ValueChanged<int> onValid;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        suffixText: 'days',
        helperText: helper,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (text) {
        final r = parseDays(text ?? '', max: max);
        return r.isOk ? null : ValidationMessages.days(r.error!, max);
      },
      onChanged: (text) {
        final r = parseDays(text, max: max);
        if (r.isOk) onValid(r.value!);
      },
    );
  }
}
