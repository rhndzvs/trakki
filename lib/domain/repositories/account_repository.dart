import '../../core/money/money.dart';
import '../models/account.dart';

abstract interface class AccountRepository {
  /// Every account, archived ones included, oldest first.
  Stream<List<Account>> watchAll();

  /// Every correction of every account, oldest first.
  Stream<List<AccountCorrection>> watchCorrections();

  Future<Account?> getById(String id);

  /// [createdAt] is now, unless several accounts are added at once and have
  /// to keep their order.
  Future<Account> add({
    required String name,
    required String iconKey,
    required Money openingAmount,
    DateTime? createdAt,
  });

  Future<void> edit(String id, {required String name, required String iconKey});

  Future<void> setArchived(String id, {required bool archived});

  /// Saves the difference [amount], which must not be zero.
  Future<void> addCorrection(
    String accountId, {
    required Money amount,
    required DateTime occurredOn,
  });
}
