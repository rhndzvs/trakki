import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../domain/calculators/category_status_calculator.dart';
import 'app_icon.dart';
import 'status_style.dart';

/// A small status label: icon plus text, never color alone (DESIGN.md
/// section 11). The caller writes [label], for example "Over by ₱320.00".
///
/// The background is the status container color and the text stays
/// `textPrimary`, so it is readable on every status. With a null [status]
/// it is a neutral label with no icon, such as "Not set".
class StatusChip extends StatelessWidget {
  const StatusChip({required this.label, required this.status, super.key});

  final String label;
  final CategoryStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final current = status;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.xl),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: current == null
            ? colors.surface2
            : StatusStyle.containerOf(current, colors),
        borderRadius: AppRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (current != null) ...[
            ExcludeSemantics(
              child: AppIcon(
                StatusStyle.iconOf(current),
                size: AppIconSize.inline,
                color: StatusStyle.colorOf(current, colors),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: context.textStyles.label.copyWith(
                color: colors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: AppTextStyles.labelHeightBehavior,
            ),
          ),
        ],
      ),
    );
  }
}
