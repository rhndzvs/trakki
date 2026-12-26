import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/budget_period.dart';
import '../models/transaction.dart';

/// An account with its amount now.
class AccountBalance {
  const AccountBalance({
    required this.account,
    required this.amount,
    required this.change,
  });

  final Account account;

  /// Can be below zero.
  final Money amount;

  /// How much [amount] changed in the period, without the opening amount.
  final Money change;
}

/// What every account holds (PRD 6.16). Always worked out, never stored:
/// the opening amount, plus corrections, plus income into the account, minus
/// expenses paid from it.
class AccountBalances {
  const AccountBalances(this.all);

  /// Pass every live account, correction, and transaction. A transaction
  /// with no account moves nothing, whatever its date. [period] is only for
  /// the changes.
  factory AccountBalances.from({
    required List<Account> accounts,
    required List<AccountCorrection> corrections,
    required List<Transaction> transactions,
    required BudgetPeriod period,
  }) {
    final amounts = {for (final a in accounts) a.id: a.openingAmount};
    final changes = {for (final a in accounts) a.id: Money.zero};
    void move(String? id, Money by, DateTime on) {
      final before = amounts[id];
      if (id == null || before == null) {
        return;
      }
      amounts[id] = before + by;
      if (period.contains(on)) {
        changes[id] = changes[id]! + by;
      }
    }

    for (final c in corrections) {
      move(c.accountId, c.amount, c.occurredOn);
    }
    for (final t in transactions) {
      move(
        t.accountId,
        t.type == TransactionType.income ? t.amount : -t.amount,
        t.occurredOn,
      );
    }
    return AccountBalances([
      for (final a in accounts)
        AccountBalance(
          account: a,
          amount: amounts[a.id]!,
          change: changes[a.id]!,
        ),
    ]);
  }

  /// In the order the accounts were given.
  final List<AccountBalance> all;

  List<AccountBalance> get active => [
    for (final b in all)
      if (!b.account.archived) b,
  ];

  List<AccountBalance> get archived => [
    for (final b in all)
      if (b.account.archived) b,
  ];

  /// Archived accounts are left out, so this is always the sum of the list
  /// the user sees.
  Money get total => active.fold(Money.zero, (sum, b) => sum + b.amount);

  /// How much the active accounts changed in the period. Adding, archiving,
  /// or restoring an account is not a change: that money was neither earned
  /// nor spent.
  Money get change => active.fold(Money.zero, (sum, b) => sum + b.change);
}
