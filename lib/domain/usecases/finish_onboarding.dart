import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/account.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../models/paydays.dart';
import '../repositories/account_repository.dart';
import '../repositories/income_source_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_runner.dart';
import '../templates/starter_template.dart';
import '../templates/template_applier.dart';
import '../validators/account_validator.dart';
import '../validators/income_validator.dart';

/// The income source entered during onboarding.
class IncomeDraft {
  const IncomeDraft({
    required this.name,
    required this.payModel,
    required this.amount,
    this.paydays = Paydays.none,
    this.accountId,
  });

  final String name;
  final PayModel payModel;

  /// Amount each payday for fixed (each month without two paydays), daily
  /// rate for per day.
  final Money amount;
  final Paydays paydays;

  /// Where the pay goes: the id of one of [OnboardingChoices.accounts], or
  /// null.
  final String? accountId;
}

/// Everything the user chose during onboarding.
class OnboardingChoices {
  const OnboardingChoices({
    required this.currencyCode,
    required this.periodStartDay,
    required this.template,
    this.accounts = const [],
    this.income,
    this.profileName,
  });

  /// Optional. Null or blank saves no name.
  final String? profileName;
  final String currencyCode;
  final int periodStartDay;
  final StarterTemplate template;

  /// In the order they are listed. Their ids only link [income] to one of
  /// them: each gets a new id when it is saved.
  final List<Account> accounts;

  /// Null when the user adds it later.
  final IncomeDraft? income;
}

/// Saves the onboarding choices and marks onboarding done.
///
/// Everything runs in one transaction, so a failure anywhere saves nothing
/// and the user can simply try again. `onboardingDone` is written last.
class FinishOnboarding {
  FinishOnboarding({
    required this._transactions,
    required this._settings,
    required this._templates,
    required this._accounts,
    required this._incomeSources,
    required this._periodIncome,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final SettingsRepository _settings;
  final TemplateApplier _templates;
  final AccountRepository _accounts;
  final IncomeSourceRepository _incomeSources;
  final PeriodIncomeRepository _periodIncome;
  final Clock _clock;

  /// Returns false and changes nothing when onboarding is already done, so
  /// a double tap or a second call can never apply a template twice.
  Future<bool> call(OnboardingChoices choices) => _transactions.run(() async {
    // Read inside the transaction, so the check and the writes are one unit.
    if ((await _settings.get()).onboardingDone) {
      return false;
    }
    await _settings.update(
      currencyCode: choices.currencyCode,
      periodStartDay: choices.periodStartDay,
    );
    await _settings.setProfileName(choices.profileName);
    final today = DateOnly.today(_clock);
    final periodKey = BudgetPeriod.containing(
      today,
      choices.periodStartDay,
    ).key;
    await _templates.apply(choices.template, periodKey);
    final savedIds = await _addAccounts(choices.accounts);
    final income = choices.income;
    if (income != null) {
      await _addIncome(income, savedIds, today: today, periodKey: periodKey);
    }
    await _settings.update(onboardingDone: true);
    return true;
  });

  /// Returns the saved id for each temporary one.
  Future<Map<String, String>> _addAccounts(List<Account> accounts) async {
    final now = _clock();
    final savedIds = <String, String>{};
    for (final (i, account) in accounts.indexed) {
      final Account(:name, :iconKey, :openingAmount) = account;
      final error = AccountValidator.check(
        name: name,
        iconKey: iconKey,
        amount: openingAmount,
      );
      if (error != null) {
        throw AccountValidationException(error);
      }
      final saved = await _accounts.add(
        name: name.trim(),
        iconKey: iconKey,
        openingAmount: openingAmount,
        // Accounts are listed by this time. Without a tie they keep the
        // order the user gave them. Never microseconds: times are compared
        // as text, and one without them is shorter and sorts last.
        createdAt: now.add(Duration(milliseconds: i)),
      );
      savedIds[account.id] = saved.id;
    }
    return savedIds;
  }

  Future<void> _addIncome(
    IncomeDraft income,
    Map<String, String> savedIds, {
    required DateTime today,
    required String periodKey,
  }) async {
    final accountId = savedIds[income.accountId];
    final error =
        IncomeValidator.name(income.name) ??
        IncomeValidator.paydays(income.paydays) ??
        IncomeValidator.amount(income.amount) ??
        (income.accountId != null && accountId == null
            ? IncomeValidationError.accountNotAvailable
            : null);
    if (error != null) {
      throw IncomeValidationException(error);
    }
    await _incomeSources.add(
      name: income.name,
      payModel: income.payModel,
      amount: income.amount,
      startsInPeriod: periodKey,
      paydays: income.paydays,
      accountId: accountId,
      // The amounts typed in setup already include any pay up to today, so
      // the app starts asking tomorrow.
      paydaysFrom: income.paydays.isSet
          ? today.add(const Duration(days: 1))
          : null,
    );
    await _periodIncome.ensurePeriod(periodKey);
  }
}
