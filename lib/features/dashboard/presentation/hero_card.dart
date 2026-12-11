import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/amount_text.dart';

/// The Dashboard's one big figure: the total allowance for the internship.
/// Sits on the light pink tint, so its muted text uses [AppColors.mutedOnTint].
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.label,
    required this.centavos,
    this.caption,
  });

  final String label;
  final int centavos;

  /// A muted line under the figure, such as the internship dates.
  final String? caption;

  static final _onTint = AppTextStyles.label.copyWith(
    color: AppColors.mutedOnTint,
  );

  @override
  Widget build(BuildContext context) {
    final value = Formatters.currency(centavos);
    return Semantics(
      label: '$label: $value${caption == null ? '' : '. $caption'}',
      excludeSemantics: true,
      child: Card(
        color: AppColors.primaryTint,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(label, style: _onTint)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              // Shrinks a little for long totals; very long ones show in
              // compact form.
              AmountText(
                centavos,
                style: AppTextStyles.heroValue,
                minScale: heroMinScale,
              ),
              if (caption != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(caption!, style: _onTint),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
