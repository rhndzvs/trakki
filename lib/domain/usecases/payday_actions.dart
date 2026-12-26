import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../calculators/payday_schedule.dart';
import '../models/account.dart';
import '../models/budget_period.dart';
import '../models/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/income_source_repository.dart';
import '../repositories/payday_answer_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/transaction_runner.dart';
import '../validators/transaction_validator.dart';
import 'transaction_actions.dart';

/// Pay the user says has arrived.
class PayDraft {
  const PayDraft({
    required this.incomeSourceId,
    required this.payday,
    required this.amount,
    required this.occurredOn,
    this.accountId,
    this.note,
  });

  final String incomeSourceId;

  /// The payday it settles. Null only for a source with no set date.
  final DateTime? payday;
  final Money amount;

  /// The day it arrived, which can be before or after [payday].
  final DateTime occurredOn;

  /// Null moves no account.
  final String? accountId;
  final String? note;

  /// The transaction it is saved as.
  TransactionDraft get transaction => TransactionDraft(
    type: TransactionType.income,
    amount: amount,
    occurredOn: occurredOn,
    accountId: accountId,
    note: note,
  );
}

/// Answers "Did your pay arrive?" (PRD 6.18). Received pay is the only thing
/// that moves an account for an income source. Each action is one
/// transaction.
///
/// Editing received pay and undoing it go through `TransactionActions`: it
/// is a transaction like any other.
class PaydayActions {
  PaydayActions({
    required this._transactions,
    required this._logged,
    required this._sources,
    required this._periodIncome,
    required this._answers,
    required this._accounts,
    required this._settings,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final TransactionRepository _logged;
  final IncomeSourceRepository _sources;
  final PeriodIncomeRepository _periodIncome;
  final PaydayAnswerRepository _answers;
  final AccountRepository _accounts;
  final SettingsRepository _settings;
  final Clock _clock;

  /// The rule [draft] breaks, or null. The database also refuses a second
  /// pay for the same payday.
  static TransactionValidationError? check(
    PayDraft draft, {
    required Account? account,
    required DateTime today,
  }) => TransactionActions.check(
    draft.transaction,
    category: null,
    account: account,
    today: today,
  );

  Future<Transaction> receive(PayDraft draft) => _transactions.run(() async {
    final today = DateOnly.today(_clock);
    final accountId = draft.accountId;
    _ensure(
      check(
        draft,
        account: accountId == null ? null : await _accounts.getById(accountId),
        today: today,
      ),
    );
    final source = await _sources.getById(draft.incomeSourceId);
    if (source == null) {
      throw StateError('No income source with id ${draft.incomeSourceId}');
    }
    final startDay = (await _settings.get()).periodStartDay;
    final payday = draft.payday;
    if (payday == null
        ? source.paydays.isSet
        : !PaydaySchedule.isPayday(source, payday, startDay)) {
      _ensure(TransactionValidationError.notAPayday);
    }
    if (payday != null) {
      if (await _isReceived(source.id, payday)) {
        _ensure(TransactionValidationError.alreadyReceived);
      }
      // A period the user never opened has no entry yet. Its budget must
      // expect this pay too.
      final key = BudgetPeriod.containing(payday, startDay).key;
      final currentKey = BudgetPeriod.containing(today, startDay).key;
      if (source.covers(key) && key.compareTo(currentKey) <= 0) {
        await _periodIncome.ensureSource(source.id, fromKey: key, toKey: key);
      }
      // So undoing this pay asks again right away.
      await _answers.clear(source.id, payday);
    }
    return _logged.add(
      type: TransactionType.income,
      amount: draft.amount,
      occurredOn: DateOnly.of(draft.occurredOn),
      incomeSourceId: source.id,
      payday: payday,
      accountId: accountId,
      note: draft.transaction.cleanNote,
    );
  });

  /// Asks again tomorrow.
  Future<void> notYet(String incomeSourceId, DateTime payday) => _answer(
    incomeSourceId,
    payday,
    () {
      return _answers.hide(incomeSourceId, payday, on: DateOnly.today(_clock));
    },
  );

  /// Never asks about this payday again. The budget does not change.
  Future<void> skip(String incomeSourceId, DateTime payday) => _answer(
    incomeSourceId,
    payday,
    () => _answers.skip(incomeSourceId, payday),
  );

  /// Received pay needs no answer, for example when two taps land at once.
  Future<void> _answer(
    String incomeSourceId,
    DateTime payday,
    Future<void> Function() write,
  ) => _transactions.run(() async {
    if (!await _isReceived(incomeSourceId, payday)) {
      await write();
    }
  });

  Future<bool> _isReceived(String incomeSourceId, DateTime payday) async =>
      (await _logged.watchPay().first).any(
        (t) => t.incomeSourceId == incomeSourceId && t.payday == payday,
      );

  static void _ensure(TransactionValidationError? error) {
    if (error != null) {
      throw TransactionValidationException(error);
    }
  }
}
