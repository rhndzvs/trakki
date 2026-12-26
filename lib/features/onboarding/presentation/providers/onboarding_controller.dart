import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/money/money.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/account.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/models/paydays.dart';
import '../../../../domain/templates/starter_template.dart';
import '../../../../domain/usecases/finish_onboarding.dart';
import 'onboarding_state.dart';
import 'setup_celebration_provider.dart';

/// Holds the onboarding answers until the user finishes the last step.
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
      // The payday fields open again with their last valid days.
      paydaysValid: true,
    );
    return true;
  }

  void setProfileName(String name) => state = state.copyWith(profileName: name);

  void selectCurrency(String code) =>
      state = state.copyWith(currencyCode: code);

  void setStartDay(int day) => state = state.copyWith(
    periodStartDay: day.clamp(
      AppSettings.minPeriodStartDay,
      AppSettings.maxPeriodStartDay,
    ),
  );

  void selectTemplate(StarterTemplate template) =>
      state = state.copyWith(template: template);

  int _accountsAdded = 0;

  void addAccount({
    required String name,
    required String iconKey,
    required Money amount,
  }) => state = state.copyWith(
    accounts: [
      ...state.accounts,
      Account(
        id: 'added-${++_accountsAdded}',
        name: name,
        iconKey: iconKey,
        openingAmount: amount,
      ),
    ],
  );

  void changeAccount(
    String id, {
    required String name,
    required String iconKey,
    required Money amount,
  }) => state = state.copyWith(
    accounts: [
      for (final account in state.accounts)
        account.id == id
            ? Account(
                id: id,
                name: name,
                iconKey: iconKey,
                openingAmount: amount,
              )
            : account,
    ],
  );

  /// Also takes it off the income, so no pay goes to a removed account.
  void removeAccount(String id) => state = state.copyWith(
    accounts: [
      for (final account in state.accounts)
        if (account.id != id) account,
    ],
    incomeAccountId: state.incomeAccountId == id ? null : state.incomeAccountId,
  );

  /// Null while a day is not valid.
  void setPaydays(Paydays? paydays) => state = state.copyWith(
    paydays: paydays ?? state.paydays,
    paydaysValid: paydays != null,
  );

  void setIncomeAccount(String? id) =>
      state = state.copyWith(incomeAccountId: id);

  void setIncomeName(String name) => state = state.copyWith(incomeName: name);

  void setPayModel(PayModel model) => state = state.copyWith(payModel: model);

  void setIncomeAmount(Money? amount) =>
      state = state.copyWith(incomeAmount: amount);

  /// Saves everything, or shows what to fix when the income name is too long,
  /// a payday is not valid, or there is no amount above zero.
  Future<void> finish() async {
    if (state.isSubmitting) {
      return;
    }
    final amount = state.incomeAmount;
    if (amount == null || !state.incomeValid) {
      state = state.copyWith(
        blockedTries: state.blockedTries + 1,
        submitFailed: false,
      );
      return;
    }
    final incomeName = state.incomeName.trim();
    await _save(
      IncomeDraft(
        name: incomeName.isEmpty
            ? OnboardingState.defaultIncomeName
            : incomeName,
        payModel: state.payModel,
        amount: amount,
        paydays: state.paydays,
        accountId: state.incomeAccountId,
      ),
    );
  }

  /// Saves everything but the income. Whatever is typed in the income fields
  /// is ignored, so an error there never blocks it.
  Future<void> finishWithoutIncome() async {
    if (!state.isSubmitting) {
      await _save(null);
    }
  }

  /// On failure nothing is saved and the screen shows an error; on success
  /// the router opens the "You're all set!" screen by itself.
  Future<void> _save(IncomeDraft? income) async {
    state = state.copyWith(isSubmitting: true, submitFailed: false);
    final choices = OnboardingChoices(
      profileName: state.profileName,
      currencyCode: state.currencyCode,
      periodStartDay: state.periodStartDay,
      template: state.template,
      accounts: state.accounts,
      income: income,
    );
    // Read before the save: this controller can be gone when it returns.
    final celebration = ref.read(setupCelebrationProvider.notifier)..start();
    try {
      final saved = await ref.read(finishOnboardingProvider).call(choices);
      if (!saved) {
        celebration.end();
      }
    } on Object catch (error) {
      debugPrint('Onboarding could not finish: $error');
      celebration.end();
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
