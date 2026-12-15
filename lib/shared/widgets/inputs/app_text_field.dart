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
/// Keeps its own text, starting from [initialValue]. Validation is decided
/// elsewhere and passed in as [errorText].
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.initialValue = '',
    this.onChanged,
    this.hintText,
    this.errorText,
    this.helperText,
    this.prefixText,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String>? onChanged;
  final String? hintText;

  /// Shown under the field and announced by screen readers.
  final String? errorText;
  final String? helperText;

  /// Text shown before the input, such as a currency symbol.
  final String? prefixText;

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
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        TextField(
          controller: _controller,
          onChanged: widget.onChanged,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: widget.hintText,
            errorText: widget.errorText,
            errorMaxLines: 3,
            helperText: widget.helperText,
            helperMaxLines: 3,
            prefixText: widget.prefixText,
            prefixStyle: AppTextStyles.body,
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
        ),
      ],
    );
  }
}
