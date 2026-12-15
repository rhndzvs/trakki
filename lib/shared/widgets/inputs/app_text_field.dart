import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// An editable text input (DESIGN.md section 6): white fill, a pencil icon,
/// and a label that is always visible above the field.
///
/// [value] is the text from the data. The field starts with it, and when it
/// changes the field shows the new text, but only while the field does not
/// have focus. While the user is typing, their text and cursor are never
/// touched, even if saved data streams back in.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.value = '',
    this.onChanged,
    this.validator,
    this.hintText,
    this.errorText,
    this.helperText,
    this.prefixText,
    this.suffixText,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
    this.leading,
    this.trailing,
  });

  /// Shown beside the input, under the label, such as stepper buttons.
  final Widget? leading;
  final Widget? trailing;

  final String label;
  final String value;
  final ValueChanged<String>? onChanged;

  /// Checks the current text and returns an error message, or null. Runs
  /// only after the user has edited the field, so an empty field from the
  /// data does not start out red.
  final String? Function(String text)? validator;

  final String? hintText;

  /// Shown under the field and announced by screen readers. Takes priority
  /// over [validator].
  final String? errorText;
  final String? helperText;

  /// Text shown before the input, such as a currency symbol.
  final String? prefixText;

  /// Text shown after the input, such as `%`.
  final String? suffixText;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool enabled;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );
  final FocusNode _focusNode = FocusNode();

  /// True once the user has typed. Reset when the text is synced from data.
  bool _edited = false;

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value &&
        !_focusNode.hasFocus &&
        _controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
      _edited = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleChanged(String text) {
    if (widget.validator != null) {
      // The error is worked out from the new text in build.
      setState(() => _edited = true);
    }
    widget.onChanged?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    final error =
        widget.errorText ??
        (_edited && validator != null ? validator(_controller.text) : null);
    final leading = widget.leading;
    final trailing = widget.trailing;
    final field = _buildField(error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),
        if (leading == null && trailing == null)
          field
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[
                leading,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(child: field),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing,
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildField(String? error) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      onChanged: _handleChanged,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: widget.hintText,
        errorText: error,
        errorMaxLines: 3,
        helperText: widget.helperText,
        helperMaxLines: 3,
        prefixText: widget.prefixText,
        prefixStyle: AppTextStyles.body,
        suffixText: widget.suffixText,
        suffixStyle: AppTextStyles.body,
        // Part of the "this is editable" signal, so screen readers can
        // skip it.
        suffixIcon: const ExcludeSemantics(
          child: AppIcon(
            AppIcons.pencilSimple,
            size: AppIconSize.inline,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
