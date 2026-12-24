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

  /// Moves to the next step. From the tour (Skip or Get started) this opens
  /// the name step, whatever tour page is showing.
  void next() {
    const steps = OnboardingStep.values;
    if (state.step.index < steps.length - 1) {
      state = state.copyWith(step: steps[state.step.index + 1]);
    }
  }

  /// Moves on without a name. Anything typed is dropped, as when skipping
  /// income: a name that is too long would make the final save fail.
  void skipName() {
    state = state.copyWith(profileName: '');
    next();
  }

  /// The tour's Next button.
  void nextTourPage() => showTourPage(state.tourPage + 1);

  /// The tour page now showing, from a swipe or a button.
  void showTourPage(int page) {
    final clamped = page.clamp(0, OnboardingState.tourPageCount - 1);
    if (clamped != state.tourPage) {
      state = state.copyWith(tourPage: clamped);
    }
  }

  /// One step back: the previous tour page, or the previous step. The name
  /// step goes back to the tour page the user left. Returns false at the
  /// very start, so the caller can leave.
  bool back() {
    if (state.isFirstStep || state.isSubmitting) {
      return false;
    }
    if (state.step == OnboardingStep.tour) {
      state = state.copyWith(tourPage: state.tourPage - 1);
      return true;
    }
    state = state.copyWith(
      step: OnboardingStep.values[state.step.index - 1],
      submitFailed: false,
    );
    return true;
  }

  void setProfileName(String name) => state = state.copyWith(profileName: name);

  void selectCurrency(String code) =>
      state = state.copyWith(currencyCode: code);

  void changeStartDay(int delta) => state = state.copyWith(
    periodStartDay: (state.periodStartDay + delta).clamp(
      AppSettings.minPeriodStartDay,
      AppSettings.maxPeriodStartDay,
    ),
  );

  /// The Intern starter is built around daily pay, so it pre-selects
  /// Per day. The user can still switch, and tapping the template that is
  /// already selected keeps their choice.
  void selectTemplate(StarterTemplate template) {
    if (template.id == state.template.id) {
      return;
    }
    state = state.copyWith(
      template: template,
      payModel: template.id == StarterTemplates.intern.id
          ? PayModel.perDay
          : PayModel.fixed,
    );
  }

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
      profileName: state.profileName,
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
