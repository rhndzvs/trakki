import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../repositories/income_source_repository.dart';
import '../repositories/period_income_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/transaction_runner.dart';
import '../templates/starter_template.dart';
import '../templates/template_applier.dart';
import '../validators/income_validator.dart';

/// The income source entered during onboarding.
class IncomeDraft {
  const IncomeDraft({
    required this.name,
    required this.payModel,
    required this.amount,
  });

  final String name;
  final PayModel payModel;

  /// Amount each month for fixed, daily rate for per day.
  final Money amount;
}

/// Everything the user chose during onboarding.
class OnboardingChoices {
  const OnboardingChoices({
    required this.currencyCode,
    required this.periodStartDay,
    required this.template,
    this.income,
    this.profileName,
  });

  /// Optional. Null or blank saves no name.
  final String? profileName;
  final String currencyCode;
  final int periodStartDay;
  final StarterTemplate template;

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
    required this._incomeSources,
    required this._periodIncome,
    required this._clock,
  });

  final TransactionRunner _transactions;
  final SettingsRepository _settings;
  final TemplateApplier _templates;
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
    final periodKey = BudgetPeriod.containing(
      DateOnly.today(_clock),
      choices.periodStartDay,
    ).key;
    await _templates.apply(choices.template, periodKey);
    final income = choices.income;
    if (income != null) {
      final nameError = IncomeValidator.name(income.name);
      if (nameError != null) {
        throw IncomeValidationException(nameError);
      }
      await _incomeSources.add(
        name: income.name,
        payModel: income.payModel,
        amount: income.amount,
        startsInPeriod: periodKey,
      );
      await _periodIncome.ensurePeriod(periodKey);
    }
    await _settings.update(onboardingDone: true);
    return true;
  });
}
