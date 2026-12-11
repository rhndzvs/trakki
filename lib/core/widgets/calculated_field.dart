import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A value the app works out. Tinted, no border, not focusable, and marked
/// with an "auto" chip so it is never mistaken for an input.
class CalculatedField extends StatelessWidget {
  const CalculatedField({
    super.key,
    required this.label,
    required this.value,
    this.detail,
  });

  final String label;
  final String value;

  /// Optional line explaining how the value was worked out.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '$label, calculated automatically: $value${detail == null ? '' : ', $detail'}',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.calculatedTint,
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.mutedOnTint,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const _AutoChip(),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: AppTextStyles.money.copyWith(fontWeight: FontWeight.w600),
            ),
            if (detail != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                detail!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedOnTint,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AutoChip extends StatelessWidget {
  const _AutoChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        // A white pill on the tint: no outline (outlines mark editable
        // fields only).
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Text(
        'auto',
        style: AppTextStyles.caption.copyWith(color: AppColors.mutedOnTint),
      ),
    );
  }
}
