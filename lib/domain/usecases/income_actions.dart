import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../models/paydays.dart';
import '../repositories/account_repository.dart';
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
    this.paydays = Paydays.none,
    this.accountId,
  });

  final String name;
  final PayModel payModel;

  /// Amount each payday for fixed (each month without two paydays), daily
  /// rate for per day. Null while the field is empty or invalid.
  final Money? amount;
  final Paydays paydays;

  /// Where the pay goes. Null when not chosen.
  final String? accountId;

  /// The first period (`YYYY-MM`) the source earns in.
  final String startsInPeriod;
}

/// Adds, edits, archives, and restores income sources with every rule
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
    required this._accounts,
    required this._settings,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final IncomeSourceRepository _sources;
  final PeriodIncomeRepository _periodIncome;
  final AccountRepository _accounts;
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
    paydays: draft.paydays,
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
        _ensure(check(draft, currentKey: currentKey));
        await _ensureAccount(draft.accountId);
        final source = await _sources.add(
          name: draft.name.trim(),
          payModel: draft.payModel,
          amount: draft.amount!,
          startsInPeriod: draft.startsInPeriod,
          paydays: draft.paydays,
          accountId: draft.accountId,
          // Never asks about a payday from before the source was added.
          paydaysFrom: _askFrom(draft.paydays),
        );
        await _periodIncome.ensureSource(
          source.id,
          fromKey: draft.startsInPeriod,
          toKey: currentKey,
        );
        return source;
      });

  /// Changes the name, paydays, and account.
  ///
  /// [fixedAmount] is required when a fixed source is paid another number of
  /// times a month than before, and left out otherwise. It counts from
  /// today's period on; earlier periods keep what they had.
  Future<void> edit(
    String id, {
    required String name,
    required Paydays paydays,
    required String? accountId,
    Money? fixedAmount,
  }) => _transactions.run(() async {
    _ensure(IncomeValidator.name(name) ?? IncomeValidator.paydays(paydays));
    final source = await _sources.getById(id);
    if (source == null) {
      throw StateError('No income source with id $id');
    }
    await _ensureAccount(accountId, keep: source.accountId);
    await _sources.rename(id, name.trim());
    await _sources.setPaydays(
      id,
      paydays: paydays,
      accountId: accountId,
      paydaysFrom: paydays == source.paydays
          ? source.paydaysFrom
          : _askFrom(paydays),
    );
    if (source.payModel == PayModel.fixed &&
        paydays.timesPaid != source.paydays.timesPaid) {
      _ensure(IncomeValidator.amount(fixedAmount));
      await _sources.changeAmount(id, fixedAmount!);
      await _periodIncome.setFixedPay(
        await _currentKey(),
        id,
        amount: fixedAmount,
        timesPaid: paydays.timesPaid,
      );
    }
  });

  DateTime? _askFrom(Paydays paydays) =>
      paydays.isSet ? DateOnly.today(_clock) : null;

  Future<void> _ensureAccount(String? accountId, {String? keep}) async =>
      _ensure(
        IncomeValidator.account(
          accountId,
          accountId == null ? null : await _accounts.getById(accountId),
          keepAccountId: keep,
        ),
      );

  static void _ensure(IncomeValidationError? error) {
    if (error != null) {
      throw IncomeValidationException(error);
    }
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
    final source = (await _sources.getById(id))!;
    // Paydays while it was archived were not worked, so never ask.
    await _sources.setPaydays(
      id,
      paydays: source.paydays,
      accountId: source.accountId,
      paydaysFrom: _askFrom(source.paydays),
    );
    await _periodIncome.ensureSource(
      id,
      fromKey: currentKey,
      toKey: currentKey,
    );
  });
}
