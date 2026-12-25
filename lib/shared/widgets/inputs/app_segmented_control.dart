import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// One choice in an [AppSegmentedControl].
class AppSegment<T> {
  const AppSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Pick one of two or three options, such as "Percent" or "Fixed amount".
///
/// The selected option gets the `primaryContainer` fill and a check icon,
/// so the choice never depends on color alone. 48 dp tall.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(
         segments.length >= 2 && segments.length <= 3,
         'Use two or three segments',
       );

  final List<AppSegment<T>> segments;
  final T selected;

  /// Null disables the control.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: context.colors.surface2,
        borderRadius: AppRadius.fullAll,
      ),
      child: Row(
        children: [
          for (final segment in segments)
            Expanded(
              child: _Segment(
                label: segment.label,
                selected: segment.value == selected,
                onTap: onChanged == null
                    ? null
                    : () => onChanged!(segment.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = onTap == null
        ? colors.textDisabled
        : selected
        ? colors.onPrimaryContainer
        : colors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primaryContainer : Colors.transparent,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: colors.pressedOverlay,
          highlightColor: colors.pressedOverlay,
          child: ConstrainedBox(
            // The outer padding brings the whole control to 48 dp.
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget - AppSpacing.sm,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    AppIcon(
                      AppIcons.checkCircleFill,
                      size: AppIconSize.inline,
                      color: color,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Flexible(
                    // Shrinks instead of cutting the label: three options at
                    // large text have little room each.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: colors.textStyles.bodyStrong.copyWith(
                          color: color,
                        ),
                        maxLines: 1,
                        softWrap: false,
                        textHeightBehavior: AppTextStyles.labelHeightBehavior,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
