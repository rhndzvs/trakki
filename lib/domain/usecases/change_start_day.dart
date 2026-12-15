import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/budget_period.dart';
import '../models/period_income.dart';
import '../repositories/income_source_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_runner.dart';

/// What a start day change did to the income data.
class StartDayChange {
  const StartDayChange({
    required this.currentKey,
    required this.sourcesMoved,
    required this.removedEntries,
    required this.keptEntries,
  });

  /// Today's period with the new start day.
  final String currentKey;

  /// Sources whose first or last period moved back to [currentKey].
  final int sourcesMoved;

  /// Untouched entries in later periods, removed so they are made again when
  /// their period begins.
  final List<PeriodIncome> removedEntries;

  /// Entries in later periods that hold data the user entered. Never
  /// removed.
  final List<PeriodIncome> keptEntries;
}

/// Saves a new month start day and keeps income sources correct
/// (ARCHITECTURE.md section 8). All in one transaction, so a failure part way
/// changes nothing.
///
/// Period keys stay as they are, but what a key covers moves with the start
/// day. When today's period gets an earlier key (day 3 to day 20 on Dec 16:
/// 2026-12 becomes 2026-11), a source that started in the old key would start
/// after today and lose this month's income, and entries made for today's old
/// period would sit in a period that has not begun.
class ChangeStartDay {
  ChangeStartDay({
    required this._transactions,
    required this._settings,
    required this._sources,
    required this._periodIncome,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final SettingsRepository _settings;
  final IncomeSourceRepository _sources;
  final PeriodIncomeRepository _periodIncome;
  final Clock _clock;

  Future<StartDayChange> call(int periodStartDay) =>
      _transactions.run(() async {
        await _settings.update(periodStartDay: periodStartDay);
        final currentKey = BudgetPeriod.containing(
          DateOnly.today(_clock),
          periodStartDay,
        ).key;
        final moved = await _sources.clampToPeriod(currentKey);
        // Today's entries first, so a later entry is compared with the
        // amount it would really get when its period begins.
        await _periodIncome.ensurePeriod(currentKey);
        final later = await _periodIncome.removeUnusedAfter(currentKey);
        return StartDayChange(
          currentKey: currentKey,
          sourcesMoved: moved,
          removedEntries: later.removed,
          keptEntries: later.kept,
        );
      });
}
