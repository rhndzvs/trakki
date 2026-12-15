import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../buttons/app_icon_button.dart';
import '../display/app_icons.dart';
import 'app_text_field.dart';

/// An editable whole number, such as workdays or onsite days, with − and +
/// buttons (DESIGN.md section 6: white fill, pencil icon).
///
/// [onChanged] gets only valid numbers inside [min] to [max] that differ
/// from [value]. Empty or out-of-range text shows an error and is never
/// reported. Like [AppTextField.value], [value] replaces the text only
/// while the field does not have focus.
class CountField extends StatelessWidget {
  const CountField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.max,
    super.key,
    this.min = 0,
    this.helperText,
    this.enabled = true,
    this.onValidityChanged,
  }) : assert(min <= max);

  final String label;

  /// The saved number. Null shows an empty field (nothing entered yet).
  final int? value;
  final ValueChanged<int> onChanged;

  /// Called on every edit with whether the text is a valid number. A form
  /// with a Save button uses it to turn Save off while the field shows an
  /// error, because [onChanged] keeps the last valid number.
  final ValueChanged<bool>? onValidityChanged;
  final int min;
  final int max;
  final String? helperText;
  final bool enabled;

  String? _validate(String text) {
    final number = int.tryParse(text);
    if (text.isEmpty || number == null) {
      return 'Enter a number.';
    }
    if (number < min || number > max) {
      return 'Enter a number from $min to $max.';
    }
    return null;
  }

  void _handleText(String text) {
    final number = int.tryParse(text);
    final valid = _validate(text) == null && number != null;
    onValidityChanged?.call(valid);
    if (valid && number != value) {
      onChanged(number);
    }
  }

  /// Steps from the saved number. Dismisses the keyboard first, so the
  /// field shows the new number when it comes back from the data.
  void _step(int delta) {
    FocusManager.instance.primaryFocus?.unfocus();
    final next = ((value ?? min) + delta).clamp(min, max);
    if (next != value) {
      // The new value replaces whatever was typed, so the field is valid.
      onValidityChanged?.call(true);
      onChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    final canDecrease = enabled && current != null && current > min;
    final canIncrease = enabled && (current == null || current < max);
    return AppTextField(
      label: label,
      value: current?.toString() ?? '',
      hintText: '$min',
      helperText: helperText,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: _validate,
      onChanged: _handleText,
      leading: AppIconButton(
        icon: AppIcons.minus,
        semanticLabel: 'Fewer ${label.toLowerCase()}',
        tonal: true,
        onPressed: canDecrease ? () => _step(-1) : null,
      ),
      trailing: AppIconButton(
        icon: AppIcons.plus,
        semanticLabel: 'More ${label.toLowerCase()}',
        tonal: true,
        onPressed: canIncrease ? () => _step(1) : null,
      ),
    );
  }
}
