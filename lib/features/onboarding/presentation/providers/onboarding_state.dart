import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/money/currencies.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/paydays.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/templates/starter_templates.dart';
import '../../../../domain/validators/income_validator.dart';

part 'onboarding_state.freezed.dart';

/// The intro tour, then the setup steps, one question each.
enum OnboardingStep {
  tour,
  profileName,
  currency,
  startDay,
  template,
  accounts,
  income;

  /// The steps "Step 1 of 6" counts (the tour has its own dots).
  static const List<OnboardingStep> setupSteps = [
    profileName,
    currency,
    startDay,
    template,
    accounts,
    income,
  ];
}

@freezed
abstract class OnboardingState with _$OnboardingState {
  const OnboardingState._();

  const factory OnboardingState({
    @Default(OnboardingStep.tour) OnboardingStep step,

    /// The intro tour page (0 to [tourPageCount] - 1). Kept while the user
    /// is on the setup steps, so going back returns to the page they left.
    /// Never saved: a new app start begins on page 1 again.
    @Default(0) int tourPage,

    /// As typed. Optional: blank means no name.
    @Default('') String profileName,
    @Default(AppSettings.defaultCurrencyCode) String currencyCode,
    @Default(AppSettings.defaultPeriodStartDay) int periodStartDay,
    @Default(StarterTemplates.fiftyThirtyTwenty) StarterTemplate template,

    /// Always valid, because the sheet accepts nothing else. The ids are only
    /// for this flow: saving gives each account a real one.
    @Default([OnboardingState.firstAccount]) List<Account> accounts,

    /// As typed. Blank is saved as [defaultIncomeName].
    @Default('') String incomeName,
    @Default(PayModel.fixed) PayModel payModel,

    /// The last valid paydays, and whether the fields hold valid ones now.
    @Default(Paydays.none) Paydays paydays,
    @Default(true) bool paydaysValid,

    /// The amount each payday or month, or the daily rate. "Start tracking"
    /// needs it.
    Money? incomeAmount,

    /// Which of [accounts] the pay goes to. Null means none.
    String? incomeAccountId,

    /// How many times the user tried to finish with a field that is not
    /// valid. A missing amount shows no error until the first one, and each
    /// one scrolls to the first error.
    @Default(0) int blockedTries,
    @Default(false) bool isSubmitting,
    @Default(false) bool submitFailed,
  }) = _OnboardingState;

  /// The name saved when it is left blank.
  static const String defaultIncomeName = 'Salary';
  static const String incomeNameHint = 'e.g. $defaultIncomeName';

  static const Account firstAccount = Account(
    id: 'cash',
    name: 'Cash',
    iconKey: AccountIconKeys.money,
    openingAmount: Money.zero,
  );

  Money get accountsTotal => accounts.fold(
    Money.zero,
    (total, account) => total + account.openingAmount,
  );

  /// Shows money in the chosen currency.
  MoneyFormatter get formatter =>
      MoneyFormatter(symbol: Currencies.byCode(currencyCode).symbol);

  bool get _hasAmount => incomeAmount?.isPositive ?? false;

  /// Whether "Start tracking" can save.
  bool get incomeValid => _hasAmount && !incomeNameTooLong && paydaysValid;

  /// The same limit as in Settings. Blank is fine here.
  bool get incomeNameTooLong =>
      IncomeValidator.name(incomeName) == IncomeValidationError.nameTooLong;

  bool get showAmountError => blockedTries > 0 && !_hasAmount;

  static const int tourPageCount = 3;

  bool get isLastTourPage => tourPage == tourPageCount - 1;

  /// The very start: back leaves the app from here.
  bool get isFirstStep => step == OnboardingStep.tour && tourPage == 0;
}
