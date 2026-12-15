import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/templates/starter_templates.dart';
import '../../../../domain/usecases/finish_onboarding.dart';
import 'onboarding_state.dart';

/// Holds the onboarding answers until the user taps "Start tracking".
/// Auto-disposed, so the answers are dropped once the flow closes.
final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void next() {
    const steps = OnboardingStep.values;
    if (state.step.index < steps.length - 1) {
      state = state.copyWith(step: steps[state.step.index + 1]);
    }
  }

  /// Returns false when already on the first step, so the caller can leave.
  bool back() {
    if (state.isFirstStep || state.isSubmitting) {
      return false;
    }
    state = state.copyWith(
      step: OnboardingStep.values[state.step.index - 1],
      submitFailed: false,
    );
    return true;
  }

  void selectCurrency(String code) =>
      state = state.copyWith(currencyCode: code);

  void changeStartDay(int delta) => state = state.copyWith(
    periodStartDay: (state.periodStartDay + delta).clamp(
      AppSettings.minPeriodStartDay,
      AppSettings.maxPeriodStartDay,
    ),
  );

  /// The Intern starter is built around daily pay, so it pre-selects
  /// Per day. The user can still switch.
  void selectTemplate(StarterTemplate template) => state = state.copyWith(
    template: template,
    payModel: template.id == StarterTemplates.intern.id
        ? PayModel.perDay
        : PayModel.fixed,
  );

  void setIncomeName(String name) => state = state.copyWith(incomeName: name);

  void setPayModel(PayModel model) => state = state.copyWith(payModel: model);

  void setIncomeAmount(Money? amount) =>
      state = state.copyWith(incomeAmount: amount);

  /// Saves everything. With [skipIncome], any income input is ignored.
  /// On failure nothing is saved and the screen shows an error; on success
  /// the router moves to the app by itself.
  Future<void> finish({bool skipIncome = false}) async {
    if (state.isSubmitting) {
      return;
    }
    final includeIncome = !skipIncome && state.hasIncomeInput;
    if (includeIncome &&
        (state.incomeNameError != null || state.incomeAmountError != null)) {
      state = state.copyWith(showIncomeErrors: true);
      return;
    }
    state = state.copyWith(isSubmitting: true, submitFailed: false);
    final choices = OnboardingChoices(
      currencyCode: state.currencyCode,
      periodStartDay: state.periodStartDay,
      template: state.template,
      income: includeIncome
          ? IncomeDraft(
              name: state.incomeName.trim(),
              payModel: state.payModel,
              amount: state.incomeAmount!,
            )
          : null,
    );
    try {
      await ref.read(finishOnboardingProvider).call(choices);
    } on Object catch (error) {
      debugPrint('Onboarding could not finish: $error');
      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, submitFailed: true);
      }
      return;
    }
    if (ref.mounted) {
      state = state.copyWith(isSubmitting: false);
    }
  }
}
