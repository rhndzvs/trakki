import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../display/money_text.dart';
import 'app_card.dart';

/// One headline amount with a label (DESIGN.md section 8). Built on
/// [AppCard]. [KpiCard.hero] is the large variant for the main figure.
///
/// The label wraps to two lines, then ends with an ellipsis; the amount is
/// one line through [MoneyText], so large amounts and large text never
/// break the layout.
class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.label,
    required this.value,
    required this.formatter,
    super.key,
    this.leading,
    this.caption,
  }) : _hero = false;

  const KpiCard.hero({
    required this.label,
    required this.value,
    required this.formatter,
    super.key,
    this.leading,
    this.caption,
  }) : _hero = true;

  final String label;
  final Money value;
  final MoneyFormatter formatter;

  /// Shown before the label, such as a `CategoryIcon`.
  final Widget? leading;

  /// A small neutral note under the amount, such as "Archived".
  final String? caption;

  final bool _hero;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  label,
                  style: _hero ? AppTextStyles.bodyStrong : AppTextStyles.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          MoneyText(
            value,
            formatter: formatter,
            style: _hero ? AppTextStyles.display : AppTextStyles.title,
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              caption!,
              style: AppTextStyles.label.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
