import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/display/app_icon.dart';
import '../../../shared/widgets/display/app_icons.dart';
import '../../../shared/widgets/navigation/app_scaffold.dart';
import '../../accounts/presentation/providers/account_providers.dart';
import '../../income/presentation/providers/payday_providers.dart';
import '../../transactions/presentation/providers/transaction_providers.dart';
import '../../transactions/presentation/widgets/transaction_sheet.dart';
import 'app_tab.dart';

/// The frame around the four main tabs: bottom navigation and the Add
/// button. Each tab screen brings its own title.
class AppShell extends ConsumerWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts the once-per-app-start check that today's period has its
    // income rows. The provider is not auto-disposed, so tab switches and
    // rebuilds do not run it again.
    ref.watch(currentPeriodReadyProvider);

    // Keeps the categories, accounts, and paydays loaded on every tab, so
    // the transaction sheet opens complete. Until all arrive (a moment after
    // app start) the Add button does nothing. If loading fails it works,
    // and the sheet shows the error.
    final hasCategories = ref.watch(
      allCategoriesProvider.select((c) => c.hasValue || c.hasError),
    );
    final hasAccounts = ref.watch(
      accountsViewProvider.select((a) => a.hasValue || a.hasError),
    );
    final hasPaydays = ref.watch(
      paydayViewProvider.select((p) => p.hasValue || p.hasError),
    );
    final canAdd = hasCategories && hasAccounts && hasPaydays;

    final current = AppTab.forLocation(location);
    // Only on the tab itself, not on a screen opened from it (Settings,
    // Notifications).
    final showsAddButton = current.showsAddButton && location == current.path;
    return AppScaffold(
      padding: EdgeInsets.zero,
      body: child,
      floatingActionButton: showsAddButton
          ? FloatingActionButton(
              onPressed: canAdd ? () => TransactionSheet.open(context) : null,
              tooltip: 'Add transaction',
              child: const AppIcon(AppIcons.plus),
            )
          : null,
      // The line is painted over the bar's top edge, so the bar's height does
      // not change. Without it, cards blend into the bar as they scroll
      // behind it.
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: context.colors.outline,
              width: AppStroke.hairline,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: current.index,
          onDestinationSelected: (index) =>
              context.go(AppTab.values[index].path),
          destinations: [
            for (final tab in AppTab.values)
              NavigationDestination(
                icon: AppIcon(tab.icon),
                selectedIcon: AppIcon(tab.activeIcon),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
