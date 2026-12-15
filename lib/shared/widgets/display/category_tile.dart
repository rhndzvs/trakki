import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';
import '../../../domain/calculators/category_status_calculator.dart';
import '../../../domain/calculators/period_summary.dart';
import '../../../domain/models/category.dart';
import '../cards/app_card.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'app_progress_bar.dart';
import 'money_text.dart';
import 'status_chip.dart';
import 'status_style.dart';

/// One category's plan and progress for a period: icon, name, status,
/// progress bar, and the allocated (or target), actual, and remaining
/// amounts. Every number comes from [line]; the tile does no budget math.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.line,
    super.key,
    this.formatter = const MoneyFormatter(),
    this.onTap,
  });

  final CategoryLine line;
  final MoneyFormatter formatter;
  final VoidCallback? onTap;

  bool get _isSavings => line.category.kind == CategoryKind.savings;

  /// The allocation, or the savings target.
  Money get _base => line.target ?? line.allocated;

  /// No allocation this period, and nothing to show progress against.
  bool get _notSet => !line.hasAllocation && _base.isZero && line.actual.isZero;

  /// The status text from DESIGN.md section 11. Public so the wording can
  /// be tested on its own.
  static String statusLabel(CategoryLine line, MoneyFormatter formatter) {
    final remaining = line.remaining;
    return switch (line.status) {
      CategoryStatus.ok => 'On track',
      CategoryStatus.nearLimit =>
        '${(line.progressBasisPoints ?? 0) ~/ 100}% used',
      CategoryStatus.atLimit => 'Used all of it',
      CategoryStatus.over => 'Over by ${formatter.format(-remaining)}',
      // Saving during the period: already at or past the target is good
      // news, never a negative "to go".
      CategoryStatus.inProgress =>
        remaining.isPositive
            ? '${formatter.format(remaining)} to go'
            : 'Target reached',
      CategoryStatus.onTarget => 'Target reached',
      CategoryStatus.behindTarget =>
        'Behind target by ${formatter.format(remaining)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final category = line.category;
    final notSet = _notSet;
    return AppCard(
      onTap: onTap,
      semanticLabel: category.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryBadge(category: category),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: AppTextStyles.bodyStrong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    StatusChip(
                      label: notSet ? 'Not set' : statusLabel(line, formatter),
                      status: notSet ? null : line.status,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppProgressBar(
            basisPoints: line.progressBasisPoints,
            color: StatusStyle.colorOf(line.status),
            semanticLabel: category.name,
          ),
          const SizedBox(height: AppSpacing.md),
          _AmountRow(
            label: _isSavings ? 'Target' : 'Allocated',
            amount: _base,
            formatter: formatter,
          ),
          _AmountRow(
            label: switch (category.kind) {
              CategoryKind.spending => 'Spent',
              CategoryKind.savings => 'Saved',
              CategoryKind.rateQuantity => 'Actual',
            },
            amount: line.actual,
            formatter: formatter,
          ),
          _AmountRow(
            label: _isSavings ? 'To go' : 'Left',
            // Saving more than the target is fine, so it never goes
            // below zero to go.
            amount: _isSavings && line.remaining.isNegative
                ? Money.zero
                : line.remaining,
            formatter: formatter,
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

  final Category category;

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
          AppIcons.forCategoryKey(category.iconKey),
          size: AppIconSize.inline,
          color: CategoryColors.fromKey(category.colorKey),
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    required this.formatter,
  });

  final String label;
  final Money amount;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            flex: 2,
            child: MoneyText(
              amount,
              formatter: formatter,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
