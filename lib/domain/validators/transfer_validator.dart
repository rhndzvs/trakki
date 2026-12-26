import '../../core/money/money.dart';
import '../models/account.dart';

enum TransferValidationError {
  amountNotPositive,

  /// One of the two accounts is not chosen yet.
  accountMissing,
  sameAccount,

  /// An account no longer exists.
  accountNotFound,

  /// Archived accounts cannot be chosen. A transfer that already uses one
  /// keeps it when edited.
  archivedAccount,

  /// No transfer is dated after today.
  futureDate,
}

class TransferValidationException implements Exception {
  const TransferValidationException(this.error);

  final TransferValidationError error;

  @override
  String toString() => 'TransferValidationException(${error.name})';
}

/// Rules for transfers (ARCHITECTURE.md section 11). A transfer may be larger
/// than what the From account holds.
abstract final class TransferValidator {
  /// The first broken rule, or null. [from] and [to] are the accounts of
  /// [fromId] and [toId], looked up by the caller. [keepAccountIds] are the
  /// accounts an edited transfer already has: they may be archived.
  static TransferValidationError? check({
    required Money? amount,
    required String? fromId,
    required String? toId,
    required Account? from,
    required Account? to,
    required DateTime occurredOn,
    required DateTime today,
    Set<String> keepAccountIds = const {},
  }) {
    if (amount == null || !amount.isPositive) {
      return TransferValidationError.amountNotPositive;
    }
    if (fromId == null || toId == null) {
      return TransferValidationError.accountMissing;
    }
    if (fromId == toId) {
      return TransferValidationError.sameAccount;
    }
    for (final (id, account) in [(fromId, from), (toId, to)]) {
      if (account == null || account.id != id) {
        return TransferValidationError.accountNotFound;
      }
      if (account.archived && !keepAccountIds.contains(id)) {
        return TransferValidationError.archivedAccount;
      }
    }
    return occurredOn.isAfter(today)
        ? TransferValidationError.futureDate
        : null;
  }
}
