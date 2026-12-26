import '../models/account.dart';
import '../models/transaction.dart';

/// The account a new transaction starts with (PRD 6.16). Looked up from what
/// was logged, never stored.
abstract final class LastUsedAccount {
  /// The active account of the last logged transaction that has one (received
  /// pay left out), else the oldest active account, else null.
  ///
  /// [accounts] come oldest first, [logged] with the last logged first.
  static String? idFrom({
    required List<Account> accounts,
    required List<Transaction> logged,
  }) {
    final active = [
      for (final a in accounts)
        if (!a.archived) a.id,
    ];
    for (final t in logged) {
      // Pay goes to the same account every time. It says nothing about what
      // the user pays with.
      if (!t.isPay && active.contains(t.accountId)) {
        return t.accountId;
      }
    }
    return active.isEmpty ? null : active.first;
  }
}
