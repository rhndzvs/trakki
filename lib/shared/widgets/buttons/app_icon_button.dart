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
    this.circled = false,
    this.showDot = false,
    this.iconStart,
  }) : assert(
         !circled || (!tonal && iconStart == null),
         'A circled button has its own fill and a centered icon.',
       );

  final IconData icon;
  final String semanticLabel;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// Puts the icon on a `primaryContainer` circle, for steppers and other
  /// controls that need to stand out a little.
  final bool tonal;

  /// Puts the icon on a neutral 40 dp circle, like `ProfileAvatar`. The
  /// touch target stays 48 dp.
  final bool circled;

  /// Puts a small dot on the icon: there is something to see. The dot is
  /// silent, so [semanticLabel] has to say it too.
  final bool showDot;

  /// Distance from the button's start edge to the icon's box, to line the
  /// icon up with text near it. The touch target stays the same. Null centers
  /// the icon.
  final double? iconStart;

  @override
  Widget build(BuildContext context) {
    final style = IconButton.styleFrom(
      minimumSize: Size.square(
        circled ? AppSpacing.circleButton : AppSpacing.minTouchTarget,
      ),
      // Keeps 48 dp around the smaller circle.
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: tonal
          ? AppColors.primaryContainer
          : circled
          ? AppElevation.level2
          : Colors.transparent,
      foregroundColor: tonal
          ? AppColors.onPrimaryContainer
          : AppColors.textPrimary,
      disabledBackgroundColor: tonal || circled
          ? AppColors.surface2
          : Colors.transparent,
      disabledForegroundColor: AppColors.textDisabled,
      highlightColor: AppElevation.pressedOverlay,
      padding: switch (iconStart) {
        final start? => EdgeInsetsDirectional.only(start: start),
        null => circled ? EdgeInsets.zero : null,
      },
      alignment: iconStart == null ? null : AlignmentDirectional.centerStart,
    );
    return IconButton(
      onPressed: onPressed,
      tooltip: semanticLabel,
      style: style,
      icon: showDot
          ? Stack(
              children: [
                AppIcon(icon),
                const PositionedDirectional(top: 0, end: 0, child: _Dot()),
              ],
            )
          : AppIcon(icon),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: AppSpacing.badgeDot,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
    ),
  );
}
