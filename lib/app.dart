import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_spacing.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/settings_provider.dart';

class TrakkiApp extends StatelessWidget {
  const TrakkiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trakki',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Placeholder until navigation and screens arrive in Phase 3.
      home: const _PlaceholderHome(),
    );
  }
}

class _PlaceholderHome extends ConsumerWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final status = switch (settings) {
      AsyncData(value: null) => 'Not set up yet.',
      AsyncData() => 'Your internship is set up.',
      AsyncError() => 'Could not open your saved data.',
      _ => 'Loading…',
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Trakki', style: AppTextStyles.screenTitle),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  status,
                  style: AppTextStyles.label,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
