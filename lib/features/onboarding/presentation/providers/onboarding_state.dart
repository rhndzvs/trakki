import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/money/money.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/templates/starter_templates.dart';

part 'onboarding_state.freezed.dart';

/// The intro tour, then the setup steps, one question each.
enum OnboardingStep {
  tour,
  profileName,
  currency,
  startDay,
  template,
  income;

  /// The steps "Step 1 of 5" counts (the tour has its own dots).
  static const List<OnboardingStep> setupSteps = [
    profileName,
    currency,
    startDay,
    template,
    income,
  ];
}

/// What is wrong with the optional income input, if anything.
enum IncomeFieldError { nameEmpty, amountMissing }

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
    @Default('') String incomeName,
    @Default(PayModel.fixed) PayModel payModel,
    Money? incomeAmount,

    /// Field errors stay hidden until the user first tries to finish.
    @Default(false) bool showIncomeErrors,
    @Default(false) bool isSubmitting,
    @Default(false) bool submitFailed,
  }) = _OnboardingState;

  /// The user typed something into the income step. An untouched step means
  /// "no income yet", the same as skipping.
  bool get hasIncomeInput =>
      incomeName.trim().isNotEmpty || incomeAmount != null;

  IncomeFieldError? get incomeNameError =>
      incomeName.trim().isEmpty ? IncomeFieldError.nameEmpty : null;

  IncomeFieldError? get incomeAmountError {
    final amount = incomeAmount;
    return amount == null || !amount.isPositive
        ? IncomeFieldError.amountMissing
        : null;
  }

  static const int tourPageCount = 3;

  bool get isLastTourPage => tourPage == tourPageCount - 1;

  /// The very start: back leaves the app from here.
  bool get isFirstStep => step == OnboardingStep.tour && tourPage == 0;
}
