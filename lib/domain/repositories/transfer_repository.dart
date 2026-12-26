import '../../core/money/money.dart';
import '../models/transfer.dart';

abstract interface class TransferRepository {
  /// Every transfer from every period: newest day first, then the last one
  /// logged.
  Stream<List<Transfer>> watchAll();

  Future<Transfer?> getById(String id);

  Future<Transfer> add({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
  });

  /// Saves everything but the id. Throws [StateError] when there is no live
  /// transfer with that id.
  Future<void> update(Transfer transfer);

  /// Soft delete.
  Future<void> delete(String id);
}
