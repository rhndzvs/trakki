import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/currencies.dart';
import '../../../../domain/models/income_source.dart';
import '../../../../shared/widgets/cards/choice_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/inputs/amount_field.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../providers/onboarding_controller.dart';
import '../providers/onboarding_state.dart';
import 'step_heading.dart';

class IncomeStep extends ConsumerWidget {
  const IncomeStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final perDay = state.payModel == PayModel.perDay;
    final show = state.showIncomeErrors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(title: 'Add your income (optional)'),
        AppTextField(
          label: 'Name',
          hintText: 'Salary',
          value: state.incomeName,
          onChanged: controller.setIncomeName,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          errorText: show && state.incomeNameError != null
              ? 'Give this income a name.'
              : null,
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
        AmountField(
          label: perDay ? 'Daily rate' : 'Amount each month',
          currencySymbol: Currencies.byCode(state.currencyCode).symbol,
          value: state.incomeAmount,
          onChanged: controller.setIncomeAmount,
          textInputAction: TextInputAction.done,
          helperText: perDay
              ? "You'll enter your workdays each month on the Budget screen."
              : null,
          errorText: show && state.incomeAmountError != null
              ? _amountError(state)
              : null,
        ),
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
