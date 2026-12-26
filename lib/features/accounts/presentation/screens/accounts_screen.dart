import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/account_balances.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/account_providers.dart';
import '../widgets/account_amount.dart';
import '../widgets/account_sheet.dart';
import '../widgets/transfer_sheet.dart';

/// Every account and their total (PRD 6.16). Opened by Home's Balance card.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  static const String path = '/overview/accounts';

  static const String emptyTitle = 'No accounts yet';
  static const String emptyMessage = 'Add one to see your Balance.';
  static const String addLabel = 'Add account';
  static const String transferLabel = 'Transfer';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(accountsViewProvider);
    return AppScaffold(
      title: 'Accounts',
      leading: AppIconButton(
        icon: AppIcons.arrowLeft,
        semanticLabel: 'Back',
        onPressed: () => context.pop(),
      ),
      body: switch (view) {
        AsyncValue(:final value?) => _AccountsBody(view: value),
        AsyncValue(hasError: true) => EmptyState(
          icon: AppIcons.warning,
          message:
              "We couldn't load your accounts. Your data is still on this "
              'phone.',
          actionLabel: 'Try again',
          onAction: () => retryAccounts(ref),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _AccountsBody extends StatelessWidget {
  const _AccountsBody({required this.view});

  final AccountsView view;

  @override
  Widget build(BuildContext context) {
    final AccountsView(:balances, :formatter) = view;
    final active = balances.active;
    if (balances.all.isEmpty) {
      return EmptyState(
        title: AccountsScreen.emptyTitle,
        message: AccountsScreen.emptyMessage,
        actionLabel: AccountsScreen.addLabel,
        onAction: () => AccountSheet.open(context),
      );
    }
    return ListView(
      padding: EdgeInsets.only(
        bottom:
            AppSpacing.sectionGap + AppScaffold.contentBottomPadding(context),
      ),
      children: [
        if (active.isEmpty)
          const EmptyState(
            title: AccountsScreen.emptyTitle,
            message: AccountsScreen.emptyMessage,
          )
        else
          _TotalCard(balances: balances, formatter: formatter),
        const SizedBox(height: AppSpacing.md),
        _Actions(canTransfer: active.length >= 2),
        const SizedBox(height: AppSpacing.md),
        for (final item in active)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              onTap: () => AccountSheet.open(context, existing: item),
              child: _AccountTile(item: item, formatter: formatter),
            ),
          ),
        if (balances.archived.isNotEmpty)
          _ArchivedAccounts(items: balances.archived, formatter: formatter),
      ],
    );
  }
}

/// "Add account", with "Transfer" beside it once there are two accounts to
/// move money between.
class _Actions extends StatelessWidget {
  const _Actions({required this.canTransfer});

  final bool canTransfer;

  @override
  Widget build(BuildContext context) {
    final add = AppButton(
      label: AccountsScreen.addLabel,
      icon: AppIcons.plus,
      variant: AppButtonVariant.tonal,
      expand: true,
      // Half a small phone is narrow at large text.
      labelMaxLines: 2,
      onPressed: () => AccountSheet.open(context),
    );
    if (!canTransfer) {
      return add;
    }
    return Row(
      children: [
        Expanded(child: add),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppButton(
            label: AccountsScreen.transferLabel,
            icon: AppIcons.arrowsLeftRight,
            variant: AppButtonVariant.tonal,
            expand: true,
            labelMaxLines: 2,
            onPressed: () => TransferSheet.open(context),
          ),
        ),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.balances, required this.formatter});

  final AccountBalances balances;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) => AppCard(
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Total',
            style: context.textStyles.bodySmall.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AccountAmount(
            balances.total,
            formatter: formatter,
            style: context.textStyles.display,
          ),
        ],
      ),
    ),
  );
}

Widget _accountIcon(BuildContext context, AccountBalance item) =>
    CategoryIcon.custom(
      icon: AppIcons.forAccountKey(item.account.iconKey),
      color: context.colors.accent,
    );

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.item, required this.formatter});

  final AccountBalance item;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => AppListTile(
      leading: _accountIcon(context, item),
      title: item.account.name,
      // The amount never takes more than half the row (DESIGN.md 4).
      trailing: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
        child: AccountAmount(item.amount, formatter: formatter),
      ),
    ),
  );
}

/// The collapsed section with Restore. Shows no amounts: they are not part
/// of the total.
class _ArchivedAccounts extends ConsumerStatefulWidget {
  const _ArchivedAccounts({required this.items, required this.formatter});

  final List<AccountBalance> items;
  final MoneyFormatter formatter;

  @override
  ConsumerState<_ArchivedAccounts> createState() => _ArchivedAccountsState();
}

class _ArchivedAccountsState extends ConsumerState<_ArchivedAccounts> {
  bool _open = false;

  Future<void> _restore(AccountBalance item) async {
    // Restoring the last archived account removes this section.
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(accountActionsProvider).restore(item.account.id);
      AppSnackbar.showOn(messenger, '${item.account.name} restored');
    } on Object catch (error) {
      debugPrint('Restoring the account failed: $error');
      AppSnackbar.showOn(messenger, "Couldn't restore it. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg),
    child: AppCard(
      child: Column(
        children: [
          AppListTile(
            leading: const AppIcon(AppIcons.archive),
            title: 'Archived',
            subtitle: '${widget.items.length} archived',
            trailing: AppIcon(
              _open ? AppIcons.caretUp : AppIcons.caretDown,
              size: AppIconSize.inline,
              color: context.colors.textSecondary,
            ),
            onTap: () => setState(() => _open = !_open),
          ),
          if (_open)
            for (final item in widget.items)
              AppListTile(
                leading: _accountIcon(context, item),
                title: item.account.name,
                trailing: AppButton(
                  label: 'Restore',
                  icon: AppIcons.arrowCounterClockwise,
                  variant: AppButtonVariant.text,
                  onPressed: () => _restore(item),
                ),
              ),
        ],
      ),
    ),
  );
}
