import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import 'app_icon.dart';
import 'app_icons.dart';

/// A category's icon in its category color, on a round `surface2` badge.
/// Takes the saved icon and color keys, so unknown keys fall back safely.
/// Decorative: the category name next to it is what screen readers read.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({required this.iconKey, required this.colorKey, super.key})
    : _icon = null,
      _color = null;

  /// The same badge for something that is not a category, such as income.
  const CategoryIcon.custom({
    required IconData this._icon,
    required Color this._color,
    super.key,
  }) : iconKey = '',
       colorKey = '';

  final String iconKey;
  final String colorKey;
  final IconData? _icon;
  final Color? _color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSpacing.xxl,
        height: AppSpacing.xxl,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppElevation.level2,
          shape: BoxShape.circle,
        ),
        child: AppIcon(
          _icon ?? AppIcons.forCategoryKey(iconKey),
          size: AppIconSize.inline,
          color: _color ?? CategoryColors.fromKey(colorKey),
        ),
      ),
    );
  }
}
