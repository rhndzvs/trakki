import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/accounts/presentation/screens/accounts_screen.dart';
import '../features/budget/presentation/screens/budget_screen.dart';
import '../features/dashboard/presentation/screens/insights_screen.dart';
import '../features/dashboard/presentation/screens/notifications_screen.dart';
import '../features/dashboard/presentation/screens/overview_screen.dart';
import '../features/dashboard/presentation/screens/profile_screen.dart';
import '../features/onboarding/presentation/providers/setup_celebration_provider.dart';
import '../features/onboarding/presentation/screens/all_set_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/settings/presentation/screens/categories_screen.dart';
import '../features/settings/presentation/screens/income_sources_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/shell/presentation/app_tab.dart';
import '../features/shell/presentation/screens/startup_screen.dart';
import '../features/transactions/presentation/screens/activity_screen.dart';

abstract final class AppRoutes {
  static const String startup = '/startup';
  static const String onboarding = '/onboarding';
  static const String allSet = '/all-set';
  static final String home = AppTab.overview.path;
}

/// Where to send the user, or null to stay. [onboardingDone] is null while
/// settings are still loading. [celebrating] is true from the moment setup
/// starts to save until the user leaves the "You're all set!" screen.
String? redirectFor({
  required bool? onboardingDone,
  required String location,
  bool celebrating = false,
}) {
  String? goTo(String target) => location == target ? null : target;

  return switch (onboardingDone) {
    null => goTo(AppRoutes.startup),
    false => goTo(AppRoutes.onboarding),
    true when celebrating => goTo(AppRoutes.allSet),
    true => switch (location) {
      AppRoutes.startup ||
      AppRoutes.onboarding ||
      AppRoutes.allSet => AppRoutes.home,
      _ => null,
    },
  };
}

// go_router only detects the old `package:flutter/material.dart` MaterialApp,
// not `material_ui`'s. Without an explicit pageBuilder it falls back to pages
// with no transition, so each route builds its page itself.
Page<void> _page(GoRouterState state, Widget child) =>
    MaterialPage<void>(key: state.pageKey, child: child);

// Tabs and the startup screen switch in place, with no slide (DESIGN.md
// section 13).
Page<void> _tabPage(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

/// The app's router. Redirects follow the live settings, so finishing
/// onboarding opens the "You're all set!" screen, and leaving that opens
/// Home, with no manual navigation.
final routerProvider = Provider<GoRouter>((ref) {
  final onboardingDone = ValueNotifier<bool?>(null);
  ref.listen(
    settingsStreamProvider,
    // Keeps the last known value through a later error, so a hiccup never
    // throws the user back to the startup screen.
    (_, next) => onboardingDone.value =
        next.value?.onboardingDone ?? onboardingDone.value,
    fireImmediately: true,
  );
  final celebrating = ValueNotifier<bool>(false);
  ref.listen(
    setupCelebrationProvider,
    (_, next) => celebrating.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    initialLocation: AppRoutes.startup,
    refreshListenable: Listenable.merge([onboardingDone, celebrating]),
    redirect: (context, state) => redirectFor(
      onboardingDone: onboardingDone.value,
      celebrating: celebrating.value,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.startup,
        // No transition: the loading screen should vanish at once, not
        // slide out over the next screen.
        pageBuilder: (context, state) => _tabPage(state, const StartupScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _page(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.allSet,
        // In place, like the setup steps: the button does not move.
        pageBuilder: (context, state) => _tabPage(state, const AllSetScreen()),
      ),
      ShellRoute(
        // Not `matchedLocation`: that stays on the tab a screen was pushed
        // from, so Income sources opened from Home would count as Home.
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppTab.overview.path,
            pageBuilder: (context, state) =>
                _tabPage(state, const OverviewScreen()),
            routes: [
              // Under Home, so its tab stays highlighted.
              GoRoute(
                path: 'accounts',
                pageBuilder: (context, state) =>
                    _page(state, const AccountsScreen()),
              ),
              GoRoute(
                path: 'notifications',
                pageBuilder: (context, state) =>
                    _page(state, const NotificationsScreen()),
              ),
              GoRoute(
                path: 'profile',
                pageBuilder: (context, state) =>
                    _page(state, const ProfileScreen()),
              ),
            ],
          ),
          GoRoute(
            path: AppTab.budget.path,
            pageBuilder: (context, state) =>
                _tabPage(state, const BudgetScreen()),
          ),
          GoRoute(
            path: AppTab.activity.path,
            pageBuilder: (context, state) =>
                _tabPage(state, const ActivityScreen()),
          ),
          GoRoute(
            path: AppTab.insights.path,
            pageBuilder: (context, state) =>
                _tabPage(state, const InsightsScreen()),
          ),
          // Not a tab: Home's profile circle pushes it, so Back returns to
          // Home. The tab bar stays, with Home highlighted, and there is no
          // Add button.
          GoRoute(
            path: SettingsScreen.path,
            pageBuilder: (context, state) =>
                _page(state, const SettingsScreen()),
            routes: [
              GoRoute(
                path: 'categories',
                pageBuilder: (context, state) =>
                    _page(state, const CategoriesScreen()),
              ),
              GoRoute(
                path: 'income',
                pageBuilder: (context, state) =>
                    _page(state, const IncomeSourcesScreen()),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    onboardingDone.dispose();
    celebrating.dispose();
  });
  return router;
});
