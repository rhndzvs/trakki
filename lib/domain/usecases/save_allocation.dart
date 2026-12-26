import '../models/allocation.dart';
import '../repositories/allocation_repository.dart';

/// Saves one category's allocation for one period.
///
/// Whether the change is allowed is decided before this, with
/// `PlanChecker`; this only writes.
class SaveAllocation {
  SaveAllocation({required this._allocations});

  final AllocationRepository _allocations;

  /// Writes the allocation, creating it if missing.
  Future<void> call({
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,
    required int value,
  }) => _allocations.set(
    periodKey: periodKey,
    categoryId: categoryId,
    mode: mode,
    value: value,
  );
}
