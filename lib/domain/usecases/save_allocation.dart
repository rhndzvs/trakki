import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../repositories/allocation_repository.dart';
import '../repositories/transaction_runner.dart';

/// Saves one category's allocation for one period, and its quantity for
/// rate × quantity categories, together or not at all.
///
/// Whether the change is allowed is decided before this, with
/// `PlanChecker`; this only writes.
class SaveAllocation {
  SaveAllocation({required this._transactions, required this._allocations});

  final TransactionRunner _transactions;
  final AllocationRepository _allocations;

  /// Writes the allocation (creating it if missing). When [setUnits] is
  /// true, also writes [units], and when [unitRate] is given, this period's
  /// price per unit. The allocation exists by then, so both always have a
  /// row to go on.
  Future<void> call({
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,
    required int value,
    bool setUnits = false,
    int? units,
    Money? unitRate,
  }) => _transactions.run(() async {
    await _allocations.set(
      periodKey: periodKey,
      categoryId: categoryId,
      mode: mode,
      value: value,
    );
    if (setUnits) {
      await _allocations.setUnits(periodKey, categoryId, units);
    }
    if (unitRate != null) {
      await _allocations.setUnitRate(periodKey, categoryId, unitRate);
    }
  });
}
