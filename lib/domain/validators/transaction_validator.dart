import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';

enum TransactionValidationError {
  amountNotPositive,
  expenseNeedsCategory,
  incomeHasCategory,

  /// The expense's category no longer exists (or was deleted).
  categoryNotFound,

  /// Rate × quantity categories get their actual from rate × quantity and
  /// ignore transactions, so an expense there would never count.
  rateQuantityCategory,

  /// Archived categories cannot be chosen. A transaction that already uses
  /// one keeps it when edited.
  archivedCategory,

  /// The account no longer exists.
  accountNotFound,

  /// Archived accounts cannot be chosen. A transaction that already uses one
  /// keeps it when edited.
  archivedAccount,

  /// A savings deposit stays in the user's Balance, so no account pays it.
  savingsHasAccount,

  /// No transaction is dated after today: future periods are never set up.
  futureDate,
  noteTooLong,
}

/// Thrown by repositories and use cases when a transaction breaks a rule.
/// The UI turns [error] into a friendly message.
class TransactionValidationException implements Exception {
  const TransactionValidationException(this.error);

  final TransactionValidationError error;

  @override
  String toString() => 'TransactionValidationException(${error.name})';
}

abstract final class TransactionValidator {
  /// The longest note allowed, in characters.
  static const int maxNoteLength = 200;

  /// Returns the first rule broken, or null if the transaction is valid.
  ///
  /// The basic rules (amount, category present for expenses only) always
  /// run. The others run when their inputs are given:
  /// - [category]: the expense's category, looked up by the caller. Pass
  ///   [checkCategory] true to treat a null [category] as not found.
  /// - [occurredOn] with [today]: no dates after today.
  /// - [note]: at most [maxNoteLength] characters.
  /// - [keepCategoryId]: when editing, the category the transaction already
  ///   has. It may stay even if it has been archived since.
  /// - [accountId]: optional on any transaction but a savings deposit.
  ///   [account] is that account, looked up by the caller.
  /// - [keepAccountId]: like [keepCategoryId], for the account.
  static TransactionValidationError? check({
    required TransactionType type,
    required Money amount,
    required String? categoryId,
    Category? category,
    bool checkCategory = false,
    String? accountId,
    Account? account,
    String? keepAccountId,
    DateTime? occurredOn,
    DateTime? today,
    String? note,
    String? keepCategoryId,
  }) {
    if (!amount.isPositive) {
      return TransactionValidationError.amountNotPositive;
    }
    final basic = switch (type) {
      TransactionType.expense when categoryId == null =>
        TransactionValidationError.expenseNeedsCategory,
      TransactionType.income when categoryId != null =>
        TransactionValidationError.incomeHasCategory,
      _ => null,
    };
    if (basic != null) {
      return basic;
    }
    if (type == TransactionType.expense && checkCategory) {
      if (category == null || category.id != categoryId) {
        return TransactionValidationError.categoryNotFound;
      }
      if (category.kind == CategoryKind.rateQuantity) {
        return TransactionValidationError.rateQuantityCategory;
      }
      if (category.archived && category.id != keepCategoryId) {
        return TransactionValidationError.archivedCategory;
      }
      if (category.kind == CategoryKind.savings && accountId != null) {
        return TransactionValidationError.savingsHasAccount;
      }
    }
    if (accountId != null) {
      if (account == null || account.id != accountId) {
        return TransactionValidationError.accountNotFound;
      }
      if (account.archived && accountId != keepAccountId) {
        return TransactionValidationError.archivedAccount;
      }
    }
    if (occurredOn != null && today != null && occurredOn.isAfter(today)) {
      return TransactionValidationError.futureDate;
    }
    if (note != null && note.trim().length > maxNoteLength) {
      return TransactionValidationError.noteTooLong;
    }
    return null;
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
