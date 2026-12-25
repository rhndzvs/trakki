import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';

/// The standard container (DESIGN.md section 5): a card with a thin outline,
/// because `surface1` on the screen background is faint. No shadow.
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

  /// Fills the card with [AppGradients.base]. For Home's Balance card only
  /// (DESIGN.md section 5). Text and icons right on it must be `onPrimary`.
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
    final colors = context.colors;
    final padded = Padding(padding: padding, child: child);
    final content = prominent
        ? DecoratedBox(
            decoration: const BoxDecoration(gradient: AppGradients.base),
            child: padded,
          )
        : padded;
    // The other fills already stand out from what is behind them.
    final outlined = !prominent && !selected && level == AppSurfaceLevel.one;

    return Material(
      color: prominent
          ? colors.primary
          : selected
          ? colors.primaryContainer
          : colors.surfaceOf(level),
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: outlined
            ? BorderSide(color: colors.outline, width: AppStroke.hairline)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : Semantics(
              button: true,
              label: semanticLabel,
              child: InkWell(
                onTap: onTap,
                splashColor: colors.pressedOverlay,
                highlightColor: colors.pressedOverlay,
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
