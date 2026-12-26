import '../../core/money/money.dart';
import '../models/period_income.dart';

/// Each period keeps its own pay amount per source, so changing a source's
/// default or archiving it never changes past periods.
///
/// Writes throw `ValidationException` when a rule is broken.
abstract interface class PeriodIncomeRepository {
  Stream<List<PeriodIncome>> watchForPeriod(String periodKey);

  /// Entries with keys from [fromKey] to [toKey], both included.
  Stream<List<PeriodIncome>> watchInKeyRange(String fromKey, String toKey);

  /// Every entry of every period.
  Stream<List<PeriodIncome>> watchAll();

  /// The smallest key with a live entry, or null when there is none.
  Stream<String?> watchEarliestKey();

  /// Makes sure every source whose first and last period include
  /// [periodKey] has an entry for it. A new entry copies the amount, and how
  /// many times it is paid, from the source's latest earlier period, or uses
  /// the source's current ones if it has none. Units start empty. Safe to
  /// call repeatedly. Returns the entries created.
  Future<List<PeriodIncome>> ensurePeriod(String periodKey);

  /// Gives one source an entry in every period from [fromKey] to [toKey]
  /// (both included) that has none, oldest first, with the same amounts
  /// [ensurePeriod] would use. Units start empty. Returns the entries
  /// created.
  Future<List<PeriodIncome>> ensureSource(
    String incomeSourceId, {
    required String fromKey,
    required String toKey,
  });

  /// Changes the amount for this period only. Creates the entry if missing.
  ///
  /// [setAmount] and [setUnits] change any existing entry, but create a
  /// missing one only inside the source's first and last period
  /// (`ValidationError.outsideSourcePeriods` otherwise).
  Future<PeriodIncome> setAmount(
    String periodKey,
    String incomeSourceId,
    Money amount,
  );

  /// Changes a fixed source's amount and how many times it is paid (1 or 2)
  /// in this period. The two always change together, so a period never pays
  /// an old amount a new number of times. Creates the entry if missing.
  Future<PeriodIncome> setFixedPay(
    String periodKey,
    String incomeSourceId, {
    required Money amount,
    required int timesPaid,
  });

  /// Sets the workday count for a source in a period. Updates the existing
  /// entry if there is one, otherwise creates it with the same default
  /// amount [ensurePeriod] would use.
  Future<PeriodIncome> setUnits(
    String periodKey,
    String incomeSourceId,
    int? units,
  );

  /// Soft deletes every entry in a period after [periodKey] that holds
  /// nothing the user entered: no units, and the same pay [ensurePeriod]
  /// would give it again. Entries with data are kept and returned in `kept`.
  /// Used when the month start day changes, so entries made for today's old
  /// period are made again, from the latest amount, when their period really
  /// begins.
  Future<({List<PeriodIncome> removed, List<PeriodIncome> kept})>
  removeUnusedAfter(String periodKey);

  /// Soft delete. Does nothing if there is no entry.
  Future<void> remove(String periodKey, String incomeSourceId);
}
