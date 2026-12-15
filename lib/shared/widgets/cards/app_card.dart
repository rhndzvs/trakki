import 'package:material_ui/material_ui.dart';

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
  });

  final Widget child;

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
      color: level.color,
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
