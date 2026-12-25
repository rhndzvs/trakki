import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import 'app_icon.dart';
import 'app_icons.dart';

/// The profile circle: the first letter of [name], or a person icon without
/// one. Always a 40 dp circle in a 48 dp touch target: large text shrinks to
/// fit, so it is never cut off.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({required this.name, required this.onTap, super.key});

  static const String semanticLabel = 'Profile and settings';

  final String? name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trimmed = name?.trim() ?? '';
    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSpacing.minTouchTarget,
        // Taps just outside the circle count too.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: SizedBox.square(
              dimension: AppSpacing.circleButton,
              child: Material(
                color: colors.surface2,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  highlightColor: colors.pressedOverlay,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Center(
                      child: trimmed.isEmpty
                          ? AppIcon(AppIcons.user, color: colors.textPrimary)
                          : _Initial(name: trimmed),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      // A whole character, so an accent or an emoji is never split in half.
      name.characters.first.toUpperCase(),
      style: context.textStyles.title,
      textHeightBehavior: AppTextStyles.labelHeightBehavior,
    ),
  );
}
