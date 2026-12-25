import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/splash/presentation/widgets/splash_gate.dart';
import 'router.dart';
import 'theme/app_palette.dart';
import 'theme/app_system_bars.dart';
import 'theme/app_theme.dart';

class TrakkiApp extends ConsumerWidget {
  const TrakkiApp({this.showSplash = false, super.key});

  /// Plays the splash over the app. Only `main` turns it on, so widget tests
  /// start on the first screen.
  final bool showSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Once per app start, on onboarding too: removes backup and CSV files
    // that earlier exports left in the cache. Not auto-disposed, so
    // rebuilds never run it again.
    ref.watch(exportLeftoversCleanupProvider);
    return MaterialApp.router(
      title: 'Trakki',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // The one place that chooses the theme. For now, the phone does.
      themeMode: ThemeMode.system,
      // The new colors show at once (DESIGN.md section 13).
      themeAnimationStyle: AnimationStyle.noAnimation,
      routerConfig: ref.watch(routerProvider),
      // One place for the system bar style, so every screen matches.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppSystemBars.styleFor(context.colors.brightness),
        child: showSplash
            ? Consumer(
                // The same stream the router already loads, so choosing the
                // splash costs no extra read.
                builder: (context, ref, child) => SplashGate(
                  onboardingDone: ref.watch(
                    settingsStreamProvider.select(
                      (settings) => settings.value?.onboardingDone,
                    ),
                  ),
                  child: child!,
                ),
                child: child ?? const SizedBox.shrink(),
              )
            : child ?? const SizedBox.shrink(),
      ),
    );
  }
}
