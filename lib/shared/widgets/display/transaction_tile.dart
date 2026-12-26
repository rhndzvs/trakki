import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/transaction.dart';
import 'app_icons.dart';
import 'category_icon.dart';
import 'entry_row.dart';
import 'money_text.dart';

/// One transaction in a list: its category icon (or the income icon), the
/// note (or the category name), the category and date, and the signed
/// amount. Expenses read `-₱250.00` and income `+₱1,000.00`, so the
/// direction is in the text, not only the color. A savings deposit is stored
/// as an expense but reads `+₱500.00`: saving does not lower the balance.
/// Received pay goes by its source's name.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    super.key,
    this.category,
    this.sourceName,
    this.dateLabel,
    this.formatter = const MoneyFormatter(),
    this.onTap,
  });

  final Transaction transaction;

  /// The expense's category, archived ones included. Null for income, or
  /// when the category can no longer be found.
  final Category? category;

  /// The income source of received pay. Null for anything else.
  final String? sourceName;

  /// Replaces the full date where there is no room for it (the intro tour).
  final String? dateLabel;
  final MoneyFormatter formatter;
  final VoidCallback? onTap;

  static const String incomeLabel = 'Income';
  static const String payLabel = 'Pay';

  bool get _isIncome => transaction.type == TransactionType.income;

  bool get _isSavings => category?.kind == CategoryKind.savings;

  String get _kindName =>
      _isIncome ? sourceName ?? incomeLabel : category?.name ?? 'Expense';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final note = transaction.note;
    final date = dateLabel ?? DateFormatter.day(transaction.occurredOn);
    final cat = category;
    final hasNote = note != null && note.isNotEmpty;
    // With no note the title is already the source's name.
    final kind = sourceName != null && !hasNote ? payLabel : _kindName;
    return EntryRow(
      icon: _isIncome || cat == null
          ? CategoryIcon.custom(
              icon: _isIncome ? AppIcons.coins : AppIcons.dotsThree,
              color: _isIncome ? colors.accent : colors.textSecondary,
            )
          : CategoryIcon(iconKey: cat.iconKey, colorKey: cat.colorKey),
      title: hasNote ? note : _kindName,
      caption: '$kind · $date',
      amount: MoneyText(
        _isIncome || _isSavings ? transaction.amount : -transaction.amount,
        formatter: formatter,
        signed: true,
        textAlign: TextAlign.end,
        color: _isIncome ? colors.success : null,
      ),
      onTap: onTap,
    );
  }
}
