import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../repositories/income_source_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_runner.dart';
import '../validators/income_validator.dart';

/// What the user entered for a new income source.
class IncomeSourceDraft {
  const IncomeSourceDraft({
    required this.name,
    required this.payModel,
    required this.amount,
    required this.startsInPeriod,
  });

  final String name;
  final PayModel payModel;

  /// Amount each month for fixed, daily rate for per day. Null while the
  /// field is empty or invalid.
  final Money? amount;

  /// The first period (`YYYY-MM`) the source earns in.
  final String startsInPeriod;
}

/// Adds, renames, archives, and restores income sources with every rule
/// checked (ARCHITECTURE.md section 11). Each action is one transaction, so
/// a failure part way changes nothing.
///
/// A source counts in a period only through its `period_income` row. Rows
/// exist from the source's first period to its last (or today's), so a new
/// source never adds income to months before it started.
class IncomeActions {
  IncomeActions({
    required this._transactions,
    required this._sources,
    required this._periodIncome,
    required this._settings,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final IncomeSourceRepository _sources;
  final PeriodIncomeRepository _periodIncome;
  final SettingsRepository _settings;
  final Clock _clock;

  /// The rule [draft] breaks, or null when it can be saved. [currentKey] is
  /// today's period.
  static IncomeValidationError? check(
    IncomeSourceDraft draft, {
    required String currentKey,
  }) => IncomeValidator.check(
    name: draft.name,
    amount: draft.amount,
    startsInPeriod: draft.startsInPeriod,
    currentKey: currentKey,
  );

  Future<String> _currentKey() async => BudgetPeriod.containing(
    DateOnly.today(_clock),
    (await _settings.get()).periodStartDay,
  ).key;

  /// Adds the source and gives it a row in every period from its first
  /// through today's. Each row starts from the amount (later ones copy the
  /// one before) with empty units: a fixed source counts in each of those
  /// periods, a per-day source adds nothing until workdays are entered.
  Future<IncomeSource> add(IncomeSourceDraft draft) =>
      _transactions.run(() async {
        final currentKey = await _currentKey();
        final error = check(draft, currentKey: currentKey);
        if (error != null) {
          throw IncomeValidationException(error);
        }
        final source = await _sources.add(
          name: draft.name.trim(),
          payModel: draft.payModel,
          amount: draft.amount!,
          startsInPeriod: draft.startsInPeriod,
        );
        await _periodIncome.ensureSource(
          source.id,
          fromKey: draft.startsInPeriod,
          toKey: currentKey,
        );
        return source;
      });

  Future<void> rename(String id, String name) async {
    final error = IncomeValidator.name(name);
    if (error != null) {
      throw IncomeValidationException(error);
    }
    await _transactions.run(() => _sources.rename(id, name.trim()));
  }

  /// Today's period becomes the source's last. This and earlier periods keep
  /// their rows and income; later periods never get one.
  Future<void> archive(String id) => _transactions.run(() async {
    await _sources.archive(id, endsInPeriod: await _currentKey());
  });

  /// The source earns again from today's period on, and gets its row for
  /// today's period. Periods between the archive and today stay empty: the
  /// app cannot know what was earned then, and a fixed source would invent
  /// its full amount in each of them.
  Future<void> restore(String id) => _transactions.run(() async {
    final currentKey = await _currentKey();
    await _sources.unarchive(id, startsInPeriod: currentKey);
    await _periodIncome.ensureSource(
      id,
      fromKey: currentKey,
      toKey: currentKey,
    );
  });
}
