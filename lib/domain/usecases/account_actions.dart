import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../calculators/account_balances.dart';
import '../models/account.dart';
import '../models/budget_period.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/transaction_runner.dart';
import '../repositories/transfer_repository.dart';
import '../validators/account_validator.dart';

/// Adds, edits, corrects, archives, and restores accounts with every rule
/// checked (ARCHITECTURE.md section 11). Each action is one transaction.
class AccountActions {
  AccountActions({
    required this._transactions,
    required this._accounts,
    required this._logged,
    required this._transfers,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final AccountRepository _accounts;
  final TransactionRepository _logged;
  final TransferRepository _transfers;
  final Clock _clock;

  Future<Account> add({
    required String name,
    required String iconKey,
    required Money? amount,
  }) => _transactions.run(() {
    _ensure(
      AccountValidator.check(name: name, iconKey: iconKey, amount: amount),
    );
    return _accounts.add(
      name: name.trim(),
      iconKey: iconKey,
      openingAmount: amount!,
    );
  });

  /// Saves the name and icon. With a [newAmount], also corrects the account
  /// so it holds exactly that now. Leave it null when the user did not touch
  /// the amount: it may be below zero, which cannot be typed.
  Future<void> edit(
    String id, {
    required String name,
    required String iconKey,
    Money? newAmount,
  }) => _transactions.run(() async {
    _ensure(
      AccountValidator.check(
        name: name,
        iconKey: iconKey,
        amount: newAmount ?? Money.zero,
      ),
    );
    await _accounts.edit(id, name: name.trim(), iconKey: iconKey);
    if (newAmount == null) {
      return;
    }
    final difference = newAmount - await _amountOf(id);
    if (!difference.isZero) {
      await _accounts.addCorrection(
        id,
        amount: difference,
        occurredOn: DateOnly.today(_clock),
      );
    }
  });

  /// The account leaves the Balance but keeps its history and its amount.
  Future<void> archive(String id) =>
      _transactions.run(() => _accounts.setArchived(id, archived: true));

  Future<void> restore(String id) =>
      _transactions.run(() => _accounts.setArchived(id, archived: false));

  /// The same calculation the screens show, so a correction always lands on
  /// the typed amount.
  Future<Money> _amountOf(String id) async {
    final account = await _accounts.getById(id);
    return AccountBalances.from(
      accounts: [account!],
      corrections: await _accounts.watchCorrections().first,
      transactions: await _logged.watchWithAccount().first,
      transfers: await _transfers.watchAll().first,
      // Only for the change, which is not used here.
      period: BudgetPeriod.containing(DateOnly.today(_clock), 1),
    ).all.single.amount;
  }

  static void _ensure(AccountValidationError? error) {
    if (error != null) {
      throw AccountValidationException(error);
    }
  }
}
