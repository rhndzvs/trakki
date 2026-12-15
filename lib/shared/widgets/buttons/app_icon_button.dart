import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../display/app_icon.dart';

/// An icon-only button with a 48 dp touch target. [semanticLabel] is
/// required because there is no visible text.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.tonal = false,
  });

  final IconData icon;
  final String semanticLabel;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// Puts the icon on a `primaryContainer` circle, for steppers and other
  /// controls that need to stand out a little.
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final style = IconButton.styleFrom(
      minimumSize: const Size.square(AppSpacing.minTouchTarget),
      backgroundColor: tonal ? AppColors.primaryContainer : Colors.transparent,
      foregroundColor: tonal
          ? AppColors.onPrimaryContainer
          : AppColors.textPrimary,
      disabledBackgroundColor: tonal ? AppColors.surface2 : Colors.transparent,
      disabledForegroundColor: AppColors.textDisabled,
      highlightColor: AppElevation.pressedOverlay,
    );
    return IconButton(
      onPressed: onPressed,
      tooltip: semanticLabel,
      style: style,
      icon: AppIcon(icon),
    );
  }
}
