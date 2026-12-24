import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/currencies.dart';
import '../../../../shared/widgets/cards/choice_tile.dart';
import '../providers/onboarding_controller.dart';
import 'step_heading.dart';

class CurrencyStep extends ConsumerWidget {
  const CurrencyStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      onboardingControllerProvider.select((s) => s.currencyCode),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(title: 'Which currency do you use?'),
        for (final currency in Currencies.all) ...[
          ChoiceTile(
            title: '${currency.symbol}  ${currency.name}',
            description: currency.code,
            selected: selected == currency.code,
            onTap: () => controller.selectCurrency(currency.code),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
