import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/account.dart';
import '../models/transfer.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_runner.dart';
import '../repositories/transfer_repository.dart';
import '../validators/transfer_validator.dart';

/// Adds, edits, and deletes transfers with every rule checked
/// (ARCHITECTURE.md section 11). Each action is one transaction.
class TransferActions {
  TransferActions({
    required this._transactions,
    required this._transfers,
    required this._accounts,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final TransferRepository _transfers;
  final AccountRepository _accounts;
  final Clock _clock;

  /// The rule [draft] breaks, or null when it can be saved. [existing] is the
  /// transfer being edited.
  static TransferValidationError? check(
    TransferDraft draft, {
    required Account? from,
    required Account? to,
    required DateTime today,
    Transfer? existing,
  }) => TransferValidator.check(
    amount: draft.amount,
    fromId: draft.fromId,
    toId: draft.toId,
    from: from,
    to: to,
    occurredOn: draft.occurredOn,
    today: today,
    keepAccountIds: {?existing?.fromAccountId, ?existing?.toAccountId},
  );

  Future<Transfer> add(TransferDraft draft) => _transactions.run(() async {
    await _ensureValid(draft);
    return _transfers.add(
      fromAccountId: draft.fromId!,
      toAccountId: draft.toId!,
      amount: draft.amount!,
      occurredOn: DateOnly.of(draft.occurredOn),
    );
  });

  /// Throws [StateError] when there is no live transfer with [id].
  Future<void> edit(String id, TransferDraft draft) =>
      _transactions.run(() async {
        final existing = await _transfers.getById(id);
        if (existing == null) {
          throw StateError('No transfer with id $id');
        }
        await _ensureValid(draft, existing: existing);
        await _transfers.update(
          Transfer(
            id: id,
            fromAccountId: draft.fromId!,
            toAccountId: draft.toId!,
            amount: draft.amount!,
            occurredOn: DateOnly.of(draft.occurredOn),
          ),
        );
      });

  /// Soft delete.
  Future<void> delete(String id) => _transfers.delete(id);

  Future<void> _ensureValid(TransferDraft draft, {Transfer? existing}) async {
    Future<Account?> find(String? id) async =>
        id == null ? null : await _accounts.getById(id);
    final error = check(
      draft,
      from: await find(draft.fromId),
      to: await find(draft.toId),
      today: DateOnly.today(_clock),
      existing: existing,
    );
    if (error != null) {
      throw TransferValidationException(error);
    }
  }
}
