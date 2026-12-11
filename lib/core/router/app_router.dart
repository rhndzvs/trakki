import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers/intro_seen_provider.dart';
import '../../data/providers/plan_providers.dart';
import '../../domain/plan/plan.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/month_detail/presentation/month_detail_screen.dart';
import '../../features/months/presentation/months_screen.dart';
import '../../features/onboarding/presentation/intro_screen.dart';
import '../../features/settings/presentation/settings_editor_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../widgets/settings_topic.dart';
import '../../features/setup/presentation/setup_screen.dart';
import '../../features/setup/presentation/welcome_screen.dart';
import 'app_redirect.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'loading_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-runs the redirect whenever the saved plan or the intro flag
  // change, so finishing the intro or setup moves the user on.
  final plan = ValueNotifier<AsyncValue<Plan?>>(const AsyncValue.loading());
  final introSeen = ValueNotifier<AsyncValue<bool>>(const AsyncValue.loading());
  ref.listen(
    planProvider,
    (_, next) => plan.value = next,
    fireImmediately: true,
  );
  ref.listen(
    introSeenProvider,
    (_, next) => introSeen.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: Listenable.merge([plan, introSeen]),
    redirect: (context, state) =>
        appRedirect(plan.value, introSeen.value, state.uri.path),
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.intro,
        builder: (context, state) => const IntroScreen(),
      ),
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const SetupScreen(),
        routes: [
          // Opened from setup's first step; closing it returns to setup as
          // it was left.
          GoRoute(
            path: 'intro',
            builder: (context, state) => const IntroScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      // Outside the tab shell: opened from the gear in the app bar, with a
      // back arrow, so the bottom bar keeps only Dashboard, Add and Months.
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: ':topic',
            builder: (context, state) {
              final topic = SettingsTopic.values
                  .asNameMap()[state.pathParameters['topic']];
              // An unknown part falls back to the Settings list.
              return topic == null
                  ? const SettingsScreen()
                  : SettingsEditorScreen(topic: topic);
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(shell: shell, path: state.uri.path),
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
                      // An unknown id shows "not found".
                      monthId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    plan.dispose();
    introSeen.dispose();
  });
  return router;
});
