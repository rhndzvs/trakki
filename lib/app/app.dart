import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import 'router.dart';
import 'theme/app_system_bars.dart';
import 'theme/app_theme.dart';

class TrakkiApp extends ConsumerWidget {
  const TrakkiApp({super.key});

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
      routerConfig: ref.watch(routerProvider),
      // One place for the system bar style, so every screen matches.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppSystemBars.style,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
