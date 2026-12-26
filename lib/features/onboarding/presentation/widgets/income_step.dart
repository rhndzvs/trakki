import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../domain/validators/income_validator.dart';
import '../../../../shared/widgets/cards/choice_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/account_picker.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/inputs/calculated_field.dart';
import '../../../../shared/widgets/inputs/payday_fields.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import 'all_set/cheer_guide.dart';
import 'step_heading.dart';

class IncomeStep extends ConsumerStatefulWidget {
  const IncomeStep({super.key});

  @override
  ConsumerState<IncomeStep> createState() => _IncomeStepState();
}

class _IncomeStepState extends ConsumerState<IncomeStep> {
  static const String _nameTooLong =
      'Keep the name to ${IncomeValidator.maxNameLength} characters or fewer.';

  final GlobalKey _nameKey = GlobalKey();
  final GlobalKey _paydayKey = GlobalKey();
  final GlobalKey _amountKey = GlobalKey();
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // The next screen's pictures, so they are ready when it opens.
    CheerGuide.precache(context);
  }

  /// Brings the first field with an error into view. On a small screen, at
  /// large text, or above the keyboard it can be off screen, and the button
  /// would seem to do nothing.
  void _showFirstError() {
    final state = ref.read(onboardingControllerProvider);
    final key = state.incomeNameTooLong
        ? _nameKey
        : state.paydaysValid
        ? _amountKey
        : _paydayKey;
    // After the frame that adds the error under the field.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = key.currentContext;
      if (field != null) {
        Scrollable.ensureVisible(
          field,
          duration: AppMotion.durationFor(field),
          curve: AppMotion.curve,
          // The field's end, where its error is.
          alignment: 1,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      onboardingControllerProvider.select((s) => s.blockedTries),
      (_, _) => _showFirstError(),
    );
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final perDay = state.payModel == PayModel.perDay;
    final formatter = state.formatter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(title: 'Add your income'),
        AppTextField(
          key: _nameKey,
          label: 'Name',
          hintText: OnboardingState.incomeNameHint,
          value: state.incomeName,
          onChanged: controller.setIncomeName,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          errorText: state.incomeNameTooLong ? _nameTooLong : null,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionHeader(title: 'How are you paid?'),
        const SizedBox(height: AppSpacing.md),
        ChoiceTile(
          title: 'Fixed',
          description: 'The same amount every month.',
          selected: !perDay,
          onTap: () => controller.setPayModel(PayModel.fixed),
        ),
        const SizedBox(height: AppSpacing.sm),
        ChoiceTile(
          title: 'Per day',
          description: 'A daily rate times the days you work.',
          selected: perDay,
          onTap: () => controller.setPayModel(PayModel.perDay),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        PaydayFields(
          key: _paydayKey,
          initial: state.paydays,
          onChanged: controller.setPaydays,
        ),
        const SizedBox(height: AppSpacing.lg),
        AmountField(
          key: _amountKey,
          label: PaydayFields.amountLabel(state.payModel, state.paydays),
          currencySymbol: formatter.symbol,
          value: state.incomeAmount,
          onChanged: controller.setIncomeAmount,
          textInputAction: TextInputAction.done,
          helperText: perDay
              ? "You'll enter your workdays each month on the Budget screen."
              : null,
          errorText: state.showAmountError ? _amountError(state) : null,
        ),
        if (!perDay && state.paydays.timesPaid > 1) ...[
          const SizedBox(height: AppSpacing.lg),
          CalculatedField(
            label: PaydayFields.monthlyLabel,
            value: (state.incomeAmount ?? Money.zero).times(
              state.paydays.timesPaid,
            ),
            formatter: formatter,
          ),
        ],
        if (state.accounts.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          AccountPicker(
            label: 'Goes to',
            choices: state.accounts,
            selectedId: state.incomeAccountId,
            onSelected: controller.setIncomeAccount,
            onNone: () => controller.setIncomeAccount(null),
          ),
        ],
        if (state.submitFailed) ...[
          const SizedBox(height: AppSpacing.md),
          const _SubmitError(),
        ],
      ],
    );
  }

  static String _amountError(OnboardingState state) =>
      state.payModel == PayModel.perDay
      ? 'Enter a daily rate above zero.'
      : 'Enter an amount above zero.';
}

/// Says the save failed, and scrolls itself into view. It sits in the
/// scrolling content because at large text it is tall enough to push the
/// pinned buttons off a small screen.
class _SubmitError extends StatefulWidget {
  const _SubmitError();

  @override
  State<_SubmitError> createState() => _SubmitErrorState();
}

class _SubmitErrorState extends State<_SubmitError> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          duration: AppMotion.durationFor(context),
          curve: AppMotion.curve,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => const WarningBanner(
    message:
        "We couldn't finish setting up, and nothing was saved. "
        'Please try again.',
  );
}
