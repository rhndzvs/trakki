import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/money/money.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/templates/starter_templates.dart';

part 'onboarding_state.freezed.dart';

enum OnboardingStep { welcome, basics, template, income }

/// What is wrong with the optional income input, if anything.
enum IncomeFieldError { nameEmpty, amountMissing }

@freezed
abstract class OnboardingState with _$OnboardingState {
  const OnboardingState._();

  const factory OnboardingState({
    @Default(OnboardingStep.welcome) OnboardingStep step,
    @Default(AppSettings.defaultCurrencyCode) String currencyCode,
    @Default(AppSettings.defaultPeriodStartDay) int periodStartDay,
    @Default(StarterTemplates.blank) StarterTemplate template,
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

  bool get isFirstStep => step == OnboardingStep.welcome;
}
