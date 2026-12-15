import '../../core/money/money.dart';
import '../models/period_income.dart';

/// Each period keeps its own pay amount per source, so changing a source's
/// default or archiving it never changes past periods.
///
/// Writes throw `ValidationException` when a rule is broken.
abstract interface class PeriodIncomeRepository {
  Stream<List<PeriodIncome>> watchForPeriod(String periodKey);

  /// Makes sure every active (not archived) source has an entry for
  /// [periodKey]. A new entry copies the amount from the source's latest
  /// earlier period, or uses the source's current amount if it has none.
  /// Units start empty. Safe to call repeatedly. Returns the entries created.
  Future<List<PeriodIncome>> ensurePeriod(String periodKey);

  /// Changes the amount for this period only. Creates the entry if missing.
  Future<PeriodIncome> setAmount(
    String periodKey,
    String incomeSourceId,
    Money amount,
  );

  /// Sets the workday count for a source in a period. Updates the existing
  /// entry if there is one, otherwise creates it with the same default
  /// amount [ensurePeriod] would use.
  Future<PeriodIncome> setUnits(
    String periodKey,
    String incomeSourceId,
    int? units,
  );

  /// Soft delete. Does nothing if there is no entry.
  Future<void> remove(String periodKey, String incomeSourceId);
}
