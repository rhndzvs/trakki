import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// The standard container. No border and no shadow: depth comes from the
/// tonal [level] (DESIGN.md section 5).
///
/// Use [AppSurfaceLevel.one] for top-level cards and [AppSurfaceLevel.two]
/// for anything nested inside one. Never nest level one in level one.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.onTap,
    this.level = AppSurfaceLevel.one,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.semanticLabel,
    this.selected = false,
    this.prominent = false,
  }) : assert(
         !prominent || (onTap == null && !selected),
         'A prominent card has no pressed or selected look.',
       );

  final Widget child;

  /// Fills the card with solid `primary`. For a screen's one main figure
  /// only (DESIGN.md section 5). Everything on it must be `onPrimary`.
  final bool prominent;

  /// Fills the card with `primaryContainer`, the selected-state color
  /// (DESIGN.md section 2.1). Pair it with an icon or text so the state is
  /// never shown by color alone.
  final bool selected;

  /// When set, the card is tappable and shows a pressed overlay.
  final VoidCallback? onTap;

  final AppSurfaceLevel level;
  final EdgeInsetsGeometry padding;

  /// Read by screen readers when the card is tappable.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return Material(
      color: prominent
          ? AppColors.primary
          : selected
          ? AppColors.primaryContainer
          : level.color,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      borderRadius: AppRadius.mdAll,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : Semantics(
              button: true,
              label: semanticLabel,
              child: InkWell(
                onTap: onTap,
                splashColor: AppElevation.pressedOverlay,
                highlightColor: AppElevation.pressedOverlay,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  child: content,
                ),
              ),
            ),
    );
  }
}
