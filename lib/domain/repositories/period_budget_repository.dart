import '../models/period_budget.dart';

abstract interface class PeriodBudgetRepository {
  /// Returns the budget for [periodKey], creating it with defaults
  /// (add unallocated to savings: on) if it does not exist.
  Future<PeriodBudget> getOrCreate(String periodKey);

  /// Emits now and after every change. Creates the budget if missing.
  Stream<PeriodBudget> watch(String periodKey);

  Future<void> setAddUnallocatedToSavings(String periodKey, bool value);
}
