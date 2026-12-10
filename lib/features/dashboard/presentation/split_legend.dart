import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/theme/category_icons.dart';
import '../../../core/widgets/large_text.dart';
import '../../../domain/domain.dart';

/// One row per category: icon, name, budget and share of the allowance.
/// Icons and names carry the meaning, so color is never the only signal.
class SplitLegend extends StatelessWidget {
  const SplitLegend({super.key, required this.split});

  final BudgetSplit split;

  @override
  Widget build(BuildContext context) {
    final stacked = isLargeText(context);
    return Column(
      children: [
        for (final s in split.slices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: _Row(slice: s, stacked: stacked),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.slice, required this.stacked});

  final SplitSlice slice;

  /// With large system text the figures go under the name.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final amount = Text(
      Formatters.currency(slice.amount),
      style: AppTextStyles.money,
    );
    final share = Text(
      Formatters.percent(slice.shareBasisPoints / 100),
      style: AppTextStyles.label,
      textAlign: TextAlign.right,
    );
    final name = Text(slice.category.label, style: AppTextStyles.body);
    final icon = Icon(
      slice.category.icon,
      size: 20,
      color: slice.category.color,
    );

    if (stacked) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                name,
                Wrap(spacing: AppSpacing.sm, children: [amount, share]),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        icon,
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: name),
        const SizedBox(width: AppSpacing.sm),
        amount,
        SizedBox(width: AppSpacing.xxxl + AppSpacing.lg, child: share),
      ],
    );
  }
}
