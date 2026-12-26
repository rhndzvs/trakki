import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../display/app_icon.dart';
import '../display/app_icons.dart';

/// Picks one icon from a fixed registry (DESIGN.md section 7): the category
/// icons, unless given others.
/// Each choice is 48 dp. The selected one fills with `primaryContainer` and
/// gets a small check, so the choice never depends on color alone. Reports
/// the icon key, which is what the database stores.
class IconPicker extends StatelessWidget {
  const IconPicker({
    required this.selected,
    required this.onChanged,
    super.key,
    this.icons = AppIcons.categoryByKey,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  /// Every choice by its saved key, in the order shown.
  final Map<String, IconData> icons;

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
        for (final MapEntry(:key, value: icon) in icons.entries)
          _IconChoice(
            iconKey: key,
            icon: icon,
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
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final IconData icon;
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
                  icon,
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
