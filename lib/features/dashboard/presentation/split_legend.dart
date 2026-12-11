import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/category_colors.dart';
import '../../../core/theme/category_icons.dart';
import '../../../core/widgets/large_text.dart';
import '../../../core/widgets/text_width.dart';
import '../../../domain/plan/plan_domain.dart';

/// One row per category: icon, name, budget and share of the allowance.
/// Icons and names carry the meaning, so color is never the only signal.
/// The budgets and shares sit in fixed right-aligned columns as wide as
/// their widest figure, and the name column wraps.
class SplitLegend extends StatelessWidget {
  const SplitLegend({super.key, required this.month, required this.split});

  final PlanMonthView month;
  final PlanSplit split;

  @override
  Widget build(BuildContext context) {
    final stacked = isLargeText(context);
    final _Columns columns = (
      amount: columnWidth(context, [
        for (final s in split.slices) Formatters.currency(s.amount),
      ], _amountStyle),
      share: columnWidth(
        context,
        [for (final s in split.slices) _share(s)],
        _shareStyle,
        min: _minShareWidth,
      ),
    );
    return Column(
      children: [
        for (final s in split.slices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: _Row(
              slice: s,
              category: month.result[s.categoryId]!.category,
              stacked: stacked,
              columns: columns,
            ),
          ),
      ],
    );
  }
}

const _amountStyle = AppTextStyles.money;
const _shareStyle = AppTextStyles.label;

/// The share column is never narrower than this, so short shares such as
/// `5%` still line up with `12.25%` in other months.
const _minShareWidth = 56.0;

String _share(PlanSplitSlice s) => Formatters.percent(s.shareBasisPoints / 100);

/// Widths of the two figure columns, shared by every row.
typedef _Columns = ({double amount, double share});

class _Row extends StatelessWidget {
  const _Row({
    required this.slice,
    required this.category,
    required this.stacked,
    required this.columns,
  });

  final PlanSplitSlice slice;
  final Category category;

  /// With large system text the figures go under the name.
  final bool stacked;
  final _Columns columns;

  @override
  Widget build(BuildContext context) {
    final amount = Text(
      Formatters.currency(slice.amount),
      style: _amountStyle,
      textAlign: TextAlign.right,
      maxLines: 1,
      softWrap: false,
    );
    final share = Text(
      _share(slice),
      style: _shareStyle,
      textAlign: TextAlign.right,
      maxLines: 1,
      softWrap: false,
    );
    final name = Text(category.name, style: AppTextStyles.body);
    final icon = Icon(category.icon, size: 20, color: category.color);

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
        SizedBox(width: columns.amount, child: amount),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(width: columns.share, child: share),
      ],
    );
  }
}
