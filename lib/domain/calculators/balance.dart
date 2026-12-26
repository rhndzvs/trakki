import '../../core/money/money.dart';
import 'account_balances.dart';
import 'period_summary_batch.dart';

/// What Home's Balance card shows (PRD 6.12): the money in all accounts,
/// carried across periods, over one period's income and expenses.
///
/// The three do not add up, on purpose. Pay from income sources and per-unit
/// costs are in no account, and neither is a transaction logged without one.
class Balance {
  const Balance({
    required this.income,
    required this.expenses,
    this.total,
    this.change = Money.zero,
  });

  /// Income and expenses follow Home's active-period rule (PRD 6.8): a
  /// period with no income and no transactions counts nothing, even with
  /// onsite days entered, so [expenses] is always what Insights calls Spent.
  factory Balance.from(PeriodResult result, AccountBalances accounts) {
    final hasAccounts = accounts.active.isNotEmpty;
    return Balance(
      total: hasAccounts ? accounts.total : null,
      change: hasAccounts ? accounts.change : Money.zero,
      income: result.isActive ? result.summary.totalIncome : Money.zero,
      expenses: result.isActive ? result.summary.totalSpent : Money.zero,
    );
  }

  /// All active accounts together. Null when there are none: zero would look
  /// like a fact.
  final Money? total;

  /// How much [total] changed in the period.
  final Money change;

  final Money income;

  /// Spending and rate × quantity categories. Never savings.
  final Money expenses;

  bool get isBelowZero => total?.isNegative ?? false;
}
