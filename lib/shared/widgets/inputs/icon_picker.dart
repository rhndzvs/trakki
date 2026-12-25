import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../domain/models/category_style_keys.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// Picks one category icon from the fixed registry (DESIGN.md section 7).
/// Each choice is 48 dp. The selected one fills with `primaryContainer` and
/// gets a small check, so the choice never depends on color alone. Reports
/// the icon key, which is what the database stores.
class IconPicker extends StatelessWidget {
  const IconPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  /// "gameController" → "Game controller", for screen readers.
  static String nameOf(String key) {
    final words = key.replaceAllMapped(
      RegExp('[A-Z]'),
      (m) => ' ${m[0]!.toLowerCase()}',
    );
    return '${words[0].toUpperCase()}${words.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final key in CategoryIconKeys.all)
          _IconChoice(
            iconKey: key,
            selected: key == selected,
            onTap: () => onChanged(key),
          ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: IconPicker.nameOf(iconKey),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSpacing.minTouchTarget,
        child: Material(
          color: selected ? colors.primaryContainer : colors.surface2,
          borderRadius: AppRadius.smAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: colors.pressedOverlay,
            highlightColor: colors.pressedOverlay,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(
                  AppIcons.forCategoryKey(iconKey),
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.textPrimary,
                ),
                if (selected)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: AppIcon(
                      AppIcons.checkCircleFill,
                      size: AppIconSize.inline,
                      color: colors.accent,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
