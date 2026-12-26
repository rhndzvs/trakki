import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/transaction.dart';

/// Writes throw `TransactionValidationException` when a rule is broken.
abstract interface class TransactionRepository {
  /// Transactions on days [from] to [to], both included. Newest first.
  Stream<List<Transaction>> watchInRange(DateTime from, DateTime to);

  Stream<List<Transaction>> watchInPeriod(BudgetPeriod period);

  Stream<List<Transaction>> watchForCategoryInRange(
    String categoryId,
    DateTime from,
    DateTime to,
  );

  /// The day of the earliest live transaction, or null when there is none.
  Stream<DateTime?> watchEarliestDate();

  /// Every live transaction that names an account, the last logged first
  /// (not by its date).
  Stream<List<Transaction>> watchWithAccount();

  /// Every live received pay (`Transaction.isPay`), newest first.
  Stream<List<Transaction>> watchPay();

  Future<Transaction?> getById(String id);

  Future<Transaction> add({
    required TransactionType type,
    required Money amount,
    required DateTime occurredOn,
    String? categoryId,
    String? incomeSourceId,
    DateTime? payday,
    String? accountId,
    String? note,
  });

  Future<void> update(Transaction transaction);

  /// Soft delete.
  Future<void> delete(String id);
}
