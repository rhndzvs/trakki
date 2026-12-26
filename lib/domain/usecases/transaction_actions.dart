import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/transaction_runner.dart';
import '../validators/transaction_validator.dart';

/// What the user entered for a transaction.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.amount,
    required this.occurredOn,
    this.categoryId,
    this.accountId,
    this.note,
  });

  final TransactionType type;
  final Money amount;

  /// Calendar day only (`DateOnly`).
  final DateTime occurredOn;

  /// Required for expenses, null for income.
  final String? categoryId;

  /// Paid from (expense) or goes to (income). Null moves no account. Must be
  /// null for a savings deposit.
  final String? accountId;
  final String? note;

  /// The note as saved: trimmed, and null when blank.
  String? get cleanNote {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// Adds, edits, and deletes transactions with every rule checked
/// (ARCHITECTURE.md section 11): a valid category for expenses (not
/// archived), a valid account when there is one, no date after today, and a
/// short note.
///
/// Each action is one transaction, so the checks and the write can never see
/// different data.
class TransactionActions {
  TransactionActions({
    required this._transactions,
    required this._repository,
    required this._categories,
    required this._accounts,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final TransactionRepository _repository;
  final CategoryRepository _categories;
  final AccountRepository _accounts;
  final Clock _clock;

  /// The rule [draft] breaks, or null when it can be saved. [keepCategoryId]
  /// and [keepAccountId] are what an edited transaction already has.
  static TransactionValidationError? check(
    TransactionDraft draft, {
    required Category? category,
    required Account? account,
    required DateTime today,
    String? keepCategoryId,
    String? keepAccountId,
  }) => TransactionValidator.check(
    type: draft.type,
    amount: draft.amount,
    categoryId: draft.categoryId,
    category: category,
    checkCategory: true,
    accountId: draft.accountId,
    account: account,
    keepAccountId: keepAccountId,
    occurredOn: draft.occurredOn,
    today: today,
    note: draft.note,
    keepCategoryId: keepCategoryId,
  );

  Future<Transaction> add(TransactionDraft draft) =>
      _transactions.run(() async {
        await _ensureValid(draft);
        return _repository.add(
          type: draft.type,
          amount: draft.amount,
          occurredOn: DateOnly.of(draft.occurredOn),
          categoryId: draft.categoryId,
          accountId: draft.accountId,
          note: draft.cleanNote,
        );
      });

  /// Changes type, amount, category, account, date, and note. Received pay
  /// keeps its source and payday, and must stay income. Throws [StateError]
  /// when there is no live transaction with [id].
  Future<void> edit(String id, TransactionDraft draft) =>
      _transactions.run(() async {
        final existing = await _repository.getById(id);
        if (existing == null) {
          throw StateError('No transaction with id $id');
        }
        if (existing.isPay && draft.type != TransactionType.income) {
          throw const TransactionValidationException(
            TransactionValidationError.payIsIncome,
          );
        }
        await _ensureValid(
          draft,
          keepCategoryId: existing.categoryId,
          keepAccountId: existing.accountId,
        );
        await _repository.update(
          existing.copyWith(
            type: draft.type,
            amount: draft.amount,
            occurredOn: DateOnly.of(draft.occurredOn),
            categoryId: draft.categoryId,
            accountId: draft.accountId,
            note: draft.cleanNote,
          ),
        );
      });

  /// Soft delete.
  Future<void> delete(String id) => _repository.delete(id);

  Future<void> _ensureValid(
    TransactionDraft draft, {
    String? keepCategoryId,
    String? keepAccountId,
  }) async {
    final categoryId = draft.categoryId;
    final accountId = draft.accountId;
    final error = check(
      draft,
      category: categoryId == null
          ? null
          : await _categories.getById(categoryId),
      account: accountId == null ? null : await _accounts.getById(accountId),
      today: DateOnly.today(_clock),
      keepCategoryId: keepCategoryId,
      keepAccountId: keepAccountId,
    );
    if (error != null) {
      throw TransactionValidationException(error);
    }
  }
}
