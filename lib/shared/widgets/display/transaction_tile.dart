import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/transaction.dart';
import 'app_icons.dart';
import 'category_icon.dart';
import 'money_text.dart';

/// One transaction in a list: its category icon (or the income icon), the
/// note (or the category name), the category and date, and the signed
/// amount. Expenses read `-₱250.00` and income `+₱1,000.00`, so the
/// direction is in the text, not only the color. A savings deposit is stored
/// as an expense but reads `+₱500.00`: saving does not lower the balance.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    super.key,
    this.category,
    this.dateLabel,
    this.formatter = const MoneyFormatter(),
    this.onTap,
  });

  final Transaction transaction;

  /// The expense's category, archived ones included. Null for income, or
  /// when the category can no longer be found.
  final Category? category;

  /// Replaces the full date where there is no room for it (the intro tour).
  final String? dateLabel;
  final MoneyFormatter formatter;
  final VoidCallback? onTap;

  static const String incomeLabel = 'Income';

  bool get _isIncome => transaction.type == TransactionType.income;

  bool get _isSavings => category?.kind == CategoryKind.savings;

  String get _kindName => _isIncome ? incomeLabel : category?.name ?? 'Expense';

  @override
  Widget build(BuildContext context) {
    final note = transaction.note;
    final title = note == null || note.isEmpty ? _kindName : note;
    final date = dateLabel ?? DateFormatter.day(transaction.occurredOn);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smAll,
        splashColor: context.colors.pressedOverlay,
        highlightColor: context.colors.pressedOverlay,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  _row(context.colors, constraints, title, date),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    AppPalette colors,
    BoxConstraints constraints,
    String title,
    String date,
  ) {
    final cat = category;
    return Row(
      children: [
        if (_isIncome || cat == null)
          CategoryIcon.custom(
            icon: _isIncome ? AppIcons.coins : AppIcons.dotsThree,
            color: _isIncome ? colors.accent : colors.textSecondary,
          )
        else
          CategoryIcon(iconKey: cat.iconKey, colorKey: cat.colorKey),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: colors.textStyles.bodyStrong,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '$_kindName · $date',
                style: colors.textStyles.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // Its natural width at the right edge, but at most half
        // the row, so a huge amount never pushes the text off.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
          child: MoneyText(
            _isIncome || _isSavings ? transaction.amount : -transaction.amount,
            formatter: formatter,
            signed: true,
            textAlign: TextAlign.end,
            color: _isIncome ? colors.success : null,
          ),
        ),
      ],
    );
  }
}
