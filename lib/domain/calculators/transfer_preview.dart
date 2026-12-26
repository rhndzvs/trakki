import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/transfer.dart';
import 'account_balances.dart';

/// An account and what it would hold.
typedef AccountAfter = ({Account account, Money amount});

/// What a transfer that is not saved yet would do to its two accounts.
abstract final class TransferPreview {
  /// The accounts of [draft] it would lower to below zero, From first. That
  /// is allowed, but the user should know.
  ///
  /// [existing] is the transfer being edited: [balances] already counts it,
  /// so it is taken out first. Lowering its amount can then put the To
  /// account below zero.
  static List<AccountAfter> belowZero({
    required AccountBalances balances,
    required TransferDraft draft,
    Transfer? existing,
  }) {
    final amount = draft.amount;
    if (amount == null || draft.fromId == draft.toId) {
      return const [];
    }
    Money moved(String id, String? fromId, String? toId, Money by) => id == toId
        ? by
        : id == fromId
        ? -by
        : Money.zero;

    final result = <AccountAfter>[];
    for (final id in [draft.fromId, draft.toId]) {
      for (final b in balances.all) {
        if (b.account.id != id) {
          continue;
        }
        var after = b.amount + moved(id!, draft.fromId, draft.toId, amount);
        if (existing != null) {
          after -= moved(
            id,
            existing.fromAccountId,
            existing.toAccountId,
            existing.amount,
          );
        }
        if (after.isNegative && (after - b.amount).isNegative) {
          result.add((account: b.account, amount: after));
        }
      }
    }
    return result;
  }
}
