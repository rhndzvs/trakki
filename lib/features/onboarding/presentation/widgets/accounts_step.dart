import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../domain/models/account.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../providers/onboarding_controller.dart';
import 'setup_account_sheet.dart';
import 'step_heading.dart';

/// The user's accounts and what is in each. A row opens a sheet, which
/// accepts only valid answers, so the list always can be saved.
class AccountsStep extends ConsumerWidget {
  const AccountsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final formatter = state.formatter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
          title: 'Where is your money?',
          hint: 'Type how much is in each one.',
        ),
        for (final account in state.accounts) ...[
          AppCard(
            key: ValueKey(account.id),
            onTap: () => SetupAccountSheet.open(
              context,
              formatter: formatter,
              existing: account,
              onSave: (name, iconKey, amount) => controller.changeAccount(
                account.id,
                name: name,
                iconKey: iconKey,
                amount: amount,
              ),
              onRemove: () => controller.removeAccount(account.id),
            ),
            child: _AccountRow(account: account, formatter: formatter),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppButton(
          label: 'Add account',
          icon: AppIcons.plus,
          variant: AppButtonVariant.tonal,
          expand: true,
          labelMaxLines: 2,
          onPressed: () => SetupAccountSheet.open(
            context,
            formatter: formatter,
            onSave: (name, iconKey, amount) => controller.addAccount(
              name: name,
              iconKey: iconKey,
              amount: amount,
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, required this.formatter});

  final Account account;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => AppListTile(
      leading: CategoryIcon.custom(
        icon: AppIcons.forAccountKey(account.iconKey),
        color: context.colors.accent,
      ),
      title: account.name,
      titleMaxLines: 2,
      // The amount never takes more than half the row (DESIGN.md 4).
      trailing: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: MoneyText(account.openingAmount, formatter: formatter),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIcon(
              AppIcons.pencilSimple,
              size: AppIconSize.inline,
              color: context.colors.textSecondary,
            ),
          ],
        ),
      ),
    ),
  );
}

/// The total of every account, pinned above Continue.
class AccountsTotal extends ConsumerWidget {
  const AccountsTotal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    return LayoutBuilder(
      builder: (context, constraints) => MergeSemantics(
        child: Row(
          children: [
            Expanded(child: Text('Total', style: context.textStyles.title)),
            const SizedBox(width: AppSpacing.md),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: MoneyText(
                state.accountsTotal,
                formatter: state.formatter,
                style: context.textStyles.headline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
