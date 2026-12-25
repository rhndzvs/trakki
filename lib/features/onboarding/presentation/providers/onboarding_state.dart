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

    /// As typed. Blank is saved as [defaultIncomeName].
    @Default('') String incomeName,
    @Default(PayModel.fixed) PayModel payModel,

    /// The amount each month, or the daily rate. Required to finish.
    Money? incomeAmount,

    /// How many times the user tried to finish without an amount. The error
    /// stays hidden until the first one, and each one scrolls to it.
    @Default(0) int missingAmountTries,
    @Default(false) bool isSubmitting,
    @Default(false) bool submitFailed,
  }) = _OnboardingState;

  /// The name field's hint, and the name saved when it is left blank.
  static const String defaultIncomeName = 'Salary';

  bool get showAmountError =>
      missingAmountTries > 0 && !(incomeAmount?.isPositive ?? false);

  static const int tourPageCount = 3;

  bool get isLastTourPage => tourPage == tourPageCount - 1;

  /// The very start: back leaves the app from here.
  bool get isFirstStep => step == OnboardingStep.tour && tourPage == 0;
}
