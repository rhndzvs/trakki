import '../../core/money/money.dart';
import '../models/transaction.dart';

enum TransactionValidationError {
  amountNotPositive,
  expenseNeedsCategory,
  incomeHasCategory,
}

/// Thrown by repositories when a transaction breaks a rule. The UI turns
/// [error] into a friendly message.
class TransactionValidationException implements Exception {
  const TransactionValidationException(this.error);

  final TransactionValidationError error;

  @override
  String toString() => 'TransactionValidationException(${error.name})';
}

abstract final class TransactionValidator {
  /// Returns the first rule broken, or null if the transaction is valid.
  static TransactionValidationError? check({
    required TransactionType type,
    required Money amount,
    required String? categoryId,
  }) {
    if (!amount.isPositive) {
      return TransactionValidationError.amountNotPositive;
    }
    return switch (type) {
      TransactionType.expense when categoryId == null =>
        TransactionValidationError.expenseNeedsCategory,
      TransactionType.income when categoryId != null =>
        TransactionValidationError.incomeHasCategory,
      _ => null,
    };
  }

  /// Throws [TransactionValidationException] if the transaction is invalid.
  static void ensureValid({
    required TransactionType type,
    required Money amount,
    required String? categoryId,
  }) {
    final error = check(type: type, amount: amount, categoryId: categoryId);
    if (error != null) {
      throw TransactionValidationException(error);
    }
  }
}
