import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers/settings_provider.dart';
import '../../domain/budget_settings.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/month_detail/presentation/month_detail_screen.dart';
import '../../features/months/presentation/months_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/setup/presentation/setup_screen.dart';
import 'app_redirect.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'loading_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect whenever the saved settings change, so finishing
  // setup moves the user into the app.
  final settings = ValueNotifier<AsyncValue<BudgetSettings?>>(
    const AsyncValue.loading(),
  );
  ref.listen(
    settingsProvider,
    (_, next) => settings.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: settings,
    redirect: (context, state) => appRedirect(settings.value, state.uri.path),
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const SetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.months,
                builder: (context, state) => const MonthsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => MonthDetailScreen(
                      // An id that isn't a number shows "not found".
                      monthId: int.tryParse(state.pathParameters['id']!) ?? -1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    settings.dispose();
  });
  return router;
});
