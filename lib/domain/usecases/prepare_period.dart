import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/budget_period.dart';
import '../repositories/allocation_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/settings_repository.dart';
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
/// Only for today's period and earlier ones. A later period is left alone,
/// whoever asks: set up now, it would keep today's plan and rates even
/// after the user changes them.
///
/// One transaction, so the screen never sees half of it.
class PreparePeriod {
  PreparePeriod({
    required this._transactions,
    required this._settings,
    required this._periodIncome,
    required this._allocations,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final SettingsRepository _settings;
  final PeriodIncomeRepository _periodIncome;
  final AllocationRepository _allocations;
  final Clock _clock;

  Future<PreparedPeriod> call(String periodKey) => _transactions.run(() async {
    final startDay = (await _settings.get()).periodStartDay;
    final currentKey = BudgetPeriod.containing(
      DateOnly.today(_clock),
      startDay,
    ).key;
    // Keys are YYYY-MM, so comparing the text compares the months.
    if (periodKey.compareTo(currentKey) > 0) {
      return const PreparedPeriod();
    }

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
