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
  /// if there is one, otherwise creates it.
  Future<Allocation> set({
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,
    required int value,
  });

  /// Soft delete. Does nothing if there is no allocation.
  Future<void> remove(String periodKey, String categoryId);

  /// The period closest to [periodKey] (counted in months, [periodKey]
  /// itself included) that has at least one live allocation on a live,
  /// non-archived category. On a tie the earlier period wins. Null when no
  /// period has one.
  Future<String?> findNearestPeriodWithAllocations(String periodKey);

  /// Copies every live allocation from [fromPeriodKey] into [toPeriodKey],
  /// but only if the target has none yet. Skips archived categories. Copied
  /// rows have no guaranteed order. Returns how many were copied.
  Future<int> copyAllocations(String fromPeriodKey, String toPeriodKey);
}
