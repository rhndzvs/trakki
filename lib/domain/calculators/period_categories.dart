import '../models/allocation.dart';
import '../models/category.dart';
import '../models/transaction.dart';

/// Which categories a period shows (ARCHITECTURE.md section 9).
///
/// Archiving must never change a past period's numbers, so an archived
/// category still shows in a period where it has an allocation or live
/// transactions. Elsewhere it is hidden.
abstract final class PeriodCategories {
  /// Every active category, plus each archived one that has an allocation
  /// for [periodKey] or a transaction in [transactions]. [transactions]
  /// must already be the period's live transactions. Sorted by sort order
  /// (then name), never by repository order.
  static List<Category> forPeriod({
    required List<Category> all,
    required String periodKey,
    required List<Allocation> allocations,
    required List<Transaction> transactions,
  }) {
    final planned = {
      for (final a in allocations)
        if (a.periodKey == periodKey) a.categoryId,
    };
    final used = _usedIn(transactions);
    return _sorted(
      all.where(
        (c) => !c.archived || planned.contains(c.id) || used.contains(c.id),
      ),
    );
  }

  /// Categories the Activity filter offers: active ones a transaction can
  /// use (not rate × quantity), plus archived ones with a transaction in
  /// [transactions]. An archived category with only an allocation would
  /// give a filter that never matches, so it is left out.
  static List<Category> forActivityFilter({
    required List<Category> all,
    required List<Transaction> transactions,
  }) {
    final used = _usedIn(transactions);
    return _sorted(
      all.where(
        (c) =>
            c.kind != CategoryKind.rateQuantity &&
            (!c.archived || used.contains(c.id)),
      ),
    );
  }

  static Set<String> _usedIn(List<Transaction> transactions) => {
    for (final t in transactions)
      if (t.categoryId != null) t.categoryId!,
  };

  static List<Category> _sorted(Iterable<Category> categories) =>
      [...categories]..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
      });
}
