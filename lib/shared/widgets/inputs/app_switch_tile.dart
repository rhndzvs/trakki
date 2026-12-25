import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';

/// A setting that is on or off: label, optional helper text, and a
/// Material 3 switch. The whole row is tappable, at least 48 dp tall, and
/// read as one control by screen readers.
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.helperText,
  });

  final String label;
  final bool value;

  /// Null disables the tile.
  final ValueChanged<bool>? onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onChanged != null;
    final helper = helperText;
    return MergeSemantics(
      child: InkWell(
        onTap: enabled ? () => onChanged!(!value) : null,
        borderRadius: AppRadius.smAll,
        splashColor: colors.pressedOverlay,
        highlightColor: colors.pressedOverlay,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: context.textStyles.bodyStrong.copyWith(
                        color: enabled
                            ? colors.textPrimary
                            : colors.textDisabled,
                      ),
                    ),
                    if (helper != null)
                      Text(helper, style: context.textStyles.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
