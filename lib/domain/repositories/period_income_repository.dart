import '../models/period_income.dart';

/// Writes throw `ValidationException` when a rule is broken.
abstract interface class PeriodIncomeRepository {
  Stream<List<PeriodIncome>> watchForPeriod(String periodKey);

  /// Sets the workday count for a source in a period. Updates the existing
  /// entry if there is one, otherwise creates it.
  Future<PeriodIncome> setUnits(
    String periodKey,
    String incomeSourceId,
    int? units,
  );

  /// Soft delete. Does nothing if there is no entry.
  Future<void> remove(String periodKey, String incomeSourceId);
}
