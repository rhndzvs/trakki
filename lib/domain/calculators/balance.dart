import '../../core/money/money.dart';
import 'account_balances.dart';
import 'period_summary_batch.dart';

/// What Home's Balance card shows (PRD 6.12): the money in all accounts,
/// carried across periods, over one period's income and expenses.
///
/// The three do not add up, on purpose: a transaction logged without an
/// account is in no account.
class Balance {
  const Balance({
    required this.income,
    required this.expenses,
    this.total,
    this.change = Money.zero,
  });

  /// Income and expenses follow Home's active-period rule (PRD 6.8): a
  /// period with no income and no transactions counts nothing, so [expenses]
  /// is always what Insights calls Spent.
  factory Balance.from(PeriodResult result, AccountBalances accounts) {
    final hasAccounts = accounts.active.isNotEmpty;
    return Balance(
      total: hasAccounts ? accounts.total : null,
      change: hasAccounts ? accounts.change : Money.zero,
      income: result.isActive ? result.summary.receivedIncome : Money.zero,
      expenses: result.isActive ? result.summary.totalSpent : Money.zero,
    );
  }

  /// All active accounts together. Null when there are none: zero would look
  /// like a fact.
  final Money? total;

  /// How much [total] changed in the period.
  final Money change;

  /// Money received, never what the sources are expected to pay.
  final Money income;

  /// Spending categories. Never savings.
  final Money expenses;

  bool get isBelowZero => total?.isNegative ?? false;
}
