import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// An editable text input (DESIGN.md section 6): `surfaceInput` fill, a
/// pencil icon, and a label that is always visible above the field.
///
/// [value] is the text from the data. The field starts with it, and when it
/// changes the field shows the new text, but only while the field does not
/// have focus. While the user is typing, their text and cursor are never
/// touched, even if saved data streams back in. A [readOnly] field has no
/// typing to protect, so it always shows the new text.
///
/// The field gives up focus when the keyboard closes or the user taps outside
/// it, so no cursor or pink line stays behind.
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
    this.large = false,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.shrinkToFit = false,
    this.formatOnBlur,
  });

  /// Tidies the text when the field loses focus, such as `700` to `700.00`.
  /// It must mean the same, because [onChanged] is not called for it.
  final String Function(String text)? formatOnBlur;

  /// Makes the text and prefix smaller, never larger, while they would not
  /// fit on the line, so an amount can always be read whole. The field's
  /// height barely moves (2 dp at most). For a single line.
  final bool shrinkToFit;

  /// Shows the text in the `headline` style, for the one main input of a
  /// form, such as a transaction's amount.
  final bool large;

  /// The text cannot be typed; tapping calls [onTap] instead (for example
  /// to open a picker). It always shows [value], even while it has focus:
  /// Flutter's `TextField` can still take focus when tapped.
  final bool readOnly;
  final VoidCallback? onTap;

  /// Lines the field grows to before it scrolls. 1 for a single line.
  final int maxLines;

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

class _AppTextFieldState extends State<AppTextField>
    with WidgetsBindingObserver {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );
  late final FocusNode _focusNode = FocusNode(
    canRequestFocus: !widget.readOnly,
  );

  /// True once the user has typed. Reset when the text is synced from data.
  bool _edited = false;

  /// The keyboard's height, to notice when it closes.
  double _keyboard = 0;

  /// The touch that started outside the field, until it ends.
  PointerDownEvent? _outsideTouch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _keyboard = View.of(context).viewInsets.bottom;
  }

  /// Android's back button closes the keyboard but leaves the focus. With a
  /// hardware keyboard the height is always 0, so nothing happens then.
  @override
  void didChangeMetrics() {
    final keyboard = View.of(context).viewInsets.bottom;
    if (_keyboard > 0 && keyboard == 0) {
      _focusNode.unfocus();
    }
    _keyboard = keyboard;
  }

  void _handleFocusChange() {
    final format = widget.formatOnBlur;
    if (format == null || _focusNode.hasFocus) {
      return;
    }
    final text = format(_controller.text);
    if (text != _controller.text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  /// Only a tap counts, not a drag, so the user can scroll while typing.
  void _handleOutsideTouchEnd(PointerUpEvent up) {
    final down = _outsideTouch;
    _outsideTouch = null;
    if (down != null &&
        down.pointer == up.pointer &&
        (up.position - down.position).distance <= kTouchSlop) {
      _focusNode.unfocus();
    }
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _focusNode.canRequestFocus = !widget.readOnly;
    if (widget.value != oldWidget.value &&
        (widget.readOnly || !_focusNode.hasFocus) &&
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
    WidgetsBinding.instance.removeObserver(this);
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
    final text = context.textStyles;
    final style = widget.large ? text.headline : text.body;
    final field = widget.shrinkToFit
        ? LayoutBuilder(
            builder: (context, constraints) => ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _buildField(
                error,
                _fittedStyle(context, style, constraints.maxWidth),
              ),
            ),
          )
        : _buildField(error, style);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: text.label,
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

  /// [style], smaller when the prefix and text are wider than the field's
  /// line. The line height stays, so the field does not jump while typing.
  TextStyle _fittedStyle(BuildContext context, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: '${widget.prefixText ?? ''}${_controller.text}',
        style: style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final needed = painter.width;
    painter.dispose();
    // The left padding, the pencil, and the gap before it with the cursor
    // and some room for rounding.
    const taken = AppSpacing.lg + AppSpacing.minTouchTarget + AppSpacing.xl;
    final room = width - taken;
    if (needed <= room || room <= 0) {
      return style;
    }
    final factor = room / needed;
    return style.copyWith(
      fontSize: style.fontSize! * factor,
      height: style.height! / factor,
    );
  }

  Widget _buildField(String? error, TextStyle style) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      onChanged: _handleChanged,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      onTapOutside: (down) => _outsideTouch = down,
      onTapUpOutside: _handleOutsideTouchEnd,
      maxLines: widget.maxLines,
      minLines: 1,
      style: style,
      decoration: InputDecoration(
        hintText: widget.hintText,
        // As large as the typed text, so it lines up with the prefix.
        hintStyle: style.copyWith(color: context.colors.textHint),
        errorText: error,
        errorMaxLines: 3,
        helperText: widget.helperText,
        helperMaxLines: 3,
        prefixText: widget.prefixText,
        prefixStyle: style,
        // Material hides the prefix of an empty field without focus. There is
        // no floating label here, so this only keeps the prefix showing.
        floatingLabelBehavior: widget.prefixText == null
            ? null
            : FloatingLabelBehavior.always,
        suffixText: widget.suffixText,
        suffixStyle: context.textStyles.body,
        // Part of the "this is editable" signal, so screen readers can
        // skip it.
        suffixIcon: ExcludeSemantics(
          child: AppIcon(
            AppIcons.pencilSimple,
            size: AppIconSize.inline,
            color: context.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
