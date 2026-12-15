import '../repositories/allocation_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/transaction_runner.dart';

/// What [PreparePeriod] did.
class PreparedPeriod {
  const PreparedPeriod({this.copiedFrom});

  /// The period whose plan was copied in, or null if nothing was copied.
  final String? copiedFrom;
}

/// Gets a period ready to show, once each time it is opened:
///
/// 1. Every active income source gets its row for the period.
/// 2. If the period has no plan, the plan of the nearest period that has
///    one is copied in (PRD.md 6.4). Quantities start empty and archived
///    categories are skipped.
///
/// One transaction, so the screen never sees half of it.
class PreparePeriod {
  PreparePeriod({
    required this._transactions,
    required this._periodIncome,
    required this._allocations,
  });

  final TransactionRunner _transactions;
  final PeriodIncomeRepository _periodIncome;
  final AllocationRepository _allocations;

  Future<PreparedPeriod> call(String periodKey) => _transactions.run(() async {
    await _periodIncome.ensurePeriod(periodKey);
    final nearest = await _allocations.findNearestPeriodWithAllocations(
      periodKey,
    );
    // Nearest is this period itself when it already has a plan.
    if (nearest == null || nearest == periodKey) {
      return const PreparedPeriod();
    }
    final copied = await _allocations.copyAllocations(nearest, periodKey);
    return PreparedPeriod(copiedFrom: copied > 0 ? nearest : null);
  });
}
