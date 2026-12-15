import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/category.dart';
import '../models/transaction.dart';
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
    this.note,
  });

  final TransactionType type;
  final Money amount;

  /// Calendar day only (`DateOnly`).
  final DateTime occurredOn;

  /// Required for expenses, null for income.
  final String? categoryId;
  final String? note;

  /// The note as saved: trimmed, and null when blank.
  String? get cleanNote {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// Adds, edits, and deletes transactions with every rule checked
/// (ARCHITECTURE.md section 11): a valid category for expenses (not
/// rate × quantity, not archived), no date after today, and a short note.
///
/// Each action is one transaction, so the category check and the write
/// can never see different data.
class TransactionActions {
  TransactionActions({
    required this._transactions,
    required this._repository,
    required this._categories,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final TransactionRepository _repository;
  final CategoryRepository _categories;
  final Clock _clock;

  /// The rule [draft] breaks, or null when it can be saved. [keepCategoryId]
  /// is the category an edited transaction already has.
  static TransactionValidationError? check(
    TransactionDraft draft, {
    required Category? category,
    required DateTime today,
    String? keepCategoryId,
  }) => TransactionValidator.check(
    type: draft.type,
    amount: draft.amount,
    categoryId: draft.categoryId,
    category: category,
    checkCategory: true,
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
          note: draft.cleanNote,
        );
      });

  /// Changes type, amount, category, date, and note. Throws [StateError]
  /// when there is no live transaction with [id].
  Future<void> edit(String id, TransactionDraft draft) =>
      _transactions.run(() async {
        final existing = await _repository.getById(id);
        if (existing == null) {
          throw StateError('No transaction with id $id');
        }
        await _ensureValid(draft, keepCategoryId: existing.categoryId);
        await _repository.update(
          existing.copyWith(
            type: draft.type,
            amount: draft.amount,
            occurredOn: DateOnly.of(draft.occurredOn),
            categoryId: draft.categoryId,
            // An income source only belongs to income.
            incomeSourceId: draft.type == TransactionType.income
                ? existing.incomeSourceId
                : null,
            note: draft.cleanNote,
          ),
        );
      });

  /// Soft delete.
  Future<void> delete(String id) => _repository.delete(id);

  Future<void> _ensureValid(
    TransactionDraft draft, {
    String? keepCategoryId,
  }) async {
    final categoryId = draft.categoryId;
    final category = categoryId == null
        ? null
        : await _categories.getById(categoryId);
    final error = check(
      draft,
      category: category,
      today: DateOnly.today(_clock),
      keepCategoryId: keepCategoryId,
    );
    if (error != null) {
      throw TransactionValidationException(error);
    }
  }
}
