import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers/plan_month_views_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/add_entry_flow.dart';
import 'app_routes.dart';

/// Bottom bar: Dashboard | (+) Add entry | Months. The primary action sits
/// in the thumb zone (DESIGN.md "Visual direction"); Settings is in the app
/// bar instead. Each tab takes half the bar, so their icons sit at a quarter
/// and three quarters, and the button docked in the middle sits between them.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, required this.path});

  final StatefulNavigationShell shell;

  /// The current location, so Add starts on the month on screen.
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps month results loaded, so Add opens at once from any tab.
    ref.watch(planMonthViewsProvider.select((v) => v.hasValue));

    return Scaffold(
      body: shell,
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            addEntryFlow(context, ref, openMonthId: AppRoutes.monthIdIn(path)),
        tooltip: 'Add entry',
        // Solid brand pink: the one primary action on every tab.
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        elevation: 2,
        child: const Icon(Icons.add_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) {
          shell.goBranch(
            index,
            // Tapping the current tab again returns to its first screen.
            initialLocation: index == shell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Months',
          ),
        ],
      ),
    );
  }
}
