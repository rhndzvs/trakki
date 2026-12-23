import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';

enum AppButtonVariant {
  /// The one main action on a screen.
  primary,

  /// A softer secondary action.
  tonal,

  /// A low-emphasis action, such as "Skip for now".
  text,
}

/// The app's button. 48 dp tall, pill shaped, no border and no shadow.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.labelMaxLines = 1,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  final AppButtonVariant variant;

  /// Optional leading icon.
  final IconData? icon;

  /// Shows a spinner in place of the icon and blocks taps, so an action
  /// cannot run twice.
  final bool isLoading;

  /// Fills the available width.
  final bool expand;

  /// Above 1, a label that does not fit wraps and the button grows, so it
  /// stays whole at large text on a small phone.
  final int labelMaxLines;

  static const Size _minimumSize = Size(
    AppSpacing.minTouchTarget,
    AppSpacing.minTouchTarget,
  );

  ButtonStyle get _style {
    final (background, foreground) = switch (variant) {
      AppButtonVariant.primary => (AppColors.primary, AppColors.onPrimary),
      AppButtonVariant.tonal => (
        AppColors.primaryContainer,
        AppColors.onPrimaryContainer,
      ),
      AppButtonVariant.text => (Colors.transparent, AppColors.primary),
    };
    final isText = variant == AppButtonVariant.text;
    return ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(_minimumSize),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.fullAll),
      ),
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: const WidgetStatePropertyAll(AppTextStyles.bodyStrong),
      overlayColor: WidgetStatePropertyAll(AppElevation.pressedOverlay),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) && !isText
            ? AppColors.surface2
            : background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? AppColors.textDisabled
            : foreground,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leading = isLoading
        ? const SizedBox.square(
            dimension: AppIconSize.inline,
            child: CircularProgressIndicator(strokeWidth: AppStroke.thin),
          )
        : icon == null
        ? null
        : AppIcon(icon!, size: AppIconSize.inline);

    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      style: _style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: labelMaxLines,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: AppTextStyles.labelHeightBehavior,
            ),
          ),
        ],
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
