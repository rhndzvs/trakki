import '../../core/money/money.dart';
import '../models/allocation.dart';

/// Writes throw `ValidationException` when a rule is broken. Over-allocation
/// is not checked here; the budget logic handles it.
abstract interface class AllocationRepository {
  /// No guaranteed order. Screens order by the category sort order.
  Stream<List<Allocation>> watchForPeriod(String periodKey);

  /// Allocations with keys from [fromKey] to [toKey], both included, in one
  /// query. No guaranteed order.
  Stream<List<Allocation>> watchInKeyRange(String fromKey, String toKey);

  /// Every live allocation, in any period. No guaranteed order.
  Stream<List<Allocation>> watchAll();

  /// Sets the allocation for a category in a period. Updates the existing one
  /// if there is one (keeping its units), otherwise creates it.
  ///
  /// For a rate × quantity category the row also stores this period's
  /// [unitRate]. Without one it keeps the row's existing rate, or, for a
  /// row with none, uses the category's default rate. Other kinds never
  /// store a rate.
  Future<Allocation> set({
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,
    required int value,
    Money? unitRate,
  });

  /// Sets the quantity for a rate × quantity category. The allocation must
  /// already exist.
  Future<void> setUnits(String periodKey, String categoryId, int? units);

  /// Sets this period's price per unit for a rate × quantity category. Only
  /// this period changes. [rate] must not be negative.
  ///
  /// With no allocation yet, it creates one as fixed ₱0 with empty units:
  /// the price is known but nothing is planned, so the plan stays the
  /// user's choice and the screen shows ₱0 allocated.
  Future<void> setUnitRate(String periodKey, String categoryId, Money rate);

  /// Soft delete. Does nothing if there is no allocation.
  Future<void> remove(String periodKey, String categoryId);

  /// The period closest to [periodKey] (counted in months, [periodKey]
  /// itself included) that has at least one live allocation on a live,
  /// non-archived category. On a tie the earlier period wins. Null when no
  /// period has one.
  Future<String?> findNearestPeriodWithAllocations(String periodKey);

  /// Copies every live allocation from [fromPeriodKey] into [toPeriodKey],
  /// but only if the target has none yet. Skips archived categories and
  /// leaves units empty, because quantities change every period. Each copy
  /// keeps its source's unit rate (the category default if it has none).
  /// Copied rows have no guaranteed order. Returns how many were copied.
  Future<int> copyAllocations(String fromPeriodKey, String toPeriodKey);
}
