import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/budget/presentation/screens/budget_screen.dart';
import '../features/dashboard/presentation/screens/notifications_screen.dart';
import '../features/dashboard/presentation/screens/overview_screen.dart';
import '../features/dashboard/presentation/screens/profile_screen.dart';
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
  static final String home = AppTab.overview.path;
}

/// Where to send the user, or null to stay. [onboardingDone] is null while
/// settings are still loading.
String? redirectFor({required bool? onboardingDone, required String location}) {
  String? goTo(String target) => location == target ? null : target;

  return switch (onboardingDone) {
    null => goTo(AppRoutes.startup),
    false => goTo(AppRoutes.onboarding),
    true =>
      location == AppRoutes.startup || location == AppRoutes.onboarding
          ? AppRoutes.home
          : null,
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
/// onboarding opens the app with no manual navigation.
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

  final router = GoRouter(
    initialLocation: AppRoutes.startup,
    refreshListenable: onboardingDone,
    redirect: (context, state) => redirectFor(
      onboardingDone: onboardingDone.value,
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
            path: AppTab.settings.path,
            pageBuilder: (context, state) =>
                _tabPage(state, const SettingsScreen()),
            routes: [
              // A sub-screen inside the shell: the tab bar stays, and the
              // Add button stays hidden because it is under /settings.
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
  });
  return router;
});
