import '../../core/money/money.dart';
import '../models/category.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_runner.dart';
import '../validators/category_validator.dart';

/// What the user entered for a category.
class CategoryDraft {
  const CategoryDraft({
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorKey,
    this.unitRate,
    this.unitLabel,
  });

  final String name;
  final CategoryKind kind;
  final String iconKey;
  final String colorKey;

  /// Default rate, rate × quantity only.
  final Money? unitRate;

  /// For example "onsite day", rate × quantity only.
  final String? unitLabel;

  bool get _isRate => kind == CategoryKind.rateQuantity;

  /// Saved values: trimmed, and empty for other kinds.
  String get cleanName => name.trim();
  Money? get cleanRate => _isRate ? unitRate : null;
  String? get cleanLabel => _isRate ? unitLabel?.trim() : null;
}

/// Adds, edits, archives, restores, and reorders categories with every rule
/// checked (ARCHITECTURE.md section 11). Each action is one transaction, so
/// a failure part way changes nothing.
class CategoryActions {
  CategoryActions({required this._transactions, required this._categories});

  final TransactionRunner _transactions;
  final CategoryRepository _categories;

  /// The rule [draft] breaks, or null when it can be saved.
  static CategoryValidationError? check(CategoryDraft draft) =>
      CategoryValidator.check(
        name: draft.name,
        kind: draft.kind,
        iconKey: draft.iconKey,
        colorKey: draft.colorKey,
        unitRate: draft.unitRate,
        unitLabel: draft.unitLabel,
      );

  static void _ensureValid(CategoryDraft draft) {
    final error = check(draft);
    if (error != null) {
      throw CategoryValidationException(error);
    }
  }

  /// Adds the category at the end of the sort order.
  Future<Category> add(CategoryDraft draft) async {
    _ensureValid(draft);
    return _transactions.run(
      () => _categories.add(
        name: draft.cleanName,
        kind: draft.kind,
        iconKey: draft.iconKey,
        colorKey: draft.colorKey,
        unitRate: draft.cleanRate,
        unitLabel: draft.cleanLabel,
      ),
    );
  }

  /// Changes name, icon, and color, and for rate × quantity the default
  /// rate and unit label. The kind can never change.
  Future<void> edit(String id, CategoryDraft draft) async {
    _ensureValid(draft);
    return _transactions.run(() async {
      final existing = await _categories.getById(id);
      if (existing == null) {
        throw StateError('No category with id $id');
      }
      if (existing.kind != draft.kind) {
        throw const CategoryValidationException(
          CategoryValidationError.kindChanged,
        );
      }
      await _categories.rename(id, draft.cleanName);
      await _categories.changeIcon(id, draft.iconKey);
      await _categories.recolor(id, draft.colorKey);
      if (draft.kind == CategoryKind.rateQuantity) {
        await _categories.setDefaults(
          id,
          unitRate: draft.cleanRate,
          unitLabel: draft.cleanLabel,
        );
      }
    });
  }

  /// Hides the category from new plans, pickers, and the active list. Its
  /// past periods keep it (see `PeriodCategories`).
  Future<void> archive(String id) =>
      _transactions.run(() => _categories.archive(id));

  /// Brings it back at the end of the active list.
  Future<void> restore(String id) =>
      _transactions.run(() => _categories.unarchive(id));

  /// [activeIdsInOrder] must be exactly the active categories, each once.
  /// Sort order becomes 0 to n−1, all or nothing.
  Future<void> reorder(List<String> activeIdsInOrder) =>
      _transactions.run(() async {
        final active = await _categories.watchActive().first;
        final expected = {for (final c in active) c.id};
        final given = activeIdsInOrder.toSet();
        if (given.length != activeIdsInOrder.length ||
            given.length != expected.length ||
            !given.containsAll(expected)) {
          throw const CategoryValidationException(
            CategoryValidationError.orderMismatch,
          );
        }
        await _categories.reorder(activeIdsInOrder);
      });
}
