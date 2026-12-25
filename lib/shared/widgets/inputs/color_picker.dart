import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../domain/models/category_style_keys.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// Picks one category color from the fixed palette (DESIGN.md section 2.5).
/// Each swatch is a 48 dp circle; the selected one shows a check mark, so
/// the choice never depends on color alone. Reports the color key.
class ColorPicker extends StatelessWidget {
  const ColorPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  /// "sky" → "Sky", for screen readers.
  static String nameOf(String key) =>
      '${key[0].toUpperCase()}${key.substring(1)}';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final key in CategoryColorKeys.all)
          Semantics(
            button: true,
            selected: key == selected,
            label: nameOf(key),
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: AppSpacing.minTouchTarget,
              child: Material(
                color: colors.category(key),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(key),
                  // The check sits on a disc in the screen's color, so it
                  // reads on both light (gold) and dark (plum) swatches.
                  child: key == selected
                      ? Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.surface0,
                              shape: BoxShape.circle,
                            ),
                            child: AppIcon(
                              AppIcons.checkCircleFill,
                              color: colors.textPrimary,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
