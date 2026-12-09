import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers/intro_seen_provider.dart';
import '../../data/providers/settings_provider.dart';
import '../widgets/empty_state.dart';

/// Shown while saved data opens, or if it cannot be opened.
class LoadingScreen extends ConsumerWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed =
        ref.watch(settingsProvider).hasError ||
        ref.watch(introSeenProvider).hasError;
    return Scaffold(
      body: SafeArea(
        child: failed
            ? EmptyState(
                icon: Icons.error_rounded,
                message:
                    "Trakki couldn't open your saved data. Close the app and "
                    'open it again.',
                actionLabel: 'Try again',
                onAction: () => ref
                  ..invalidate(settingsProvider)
                  ..invalidate(introSeenProvider),
              )
            : const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Opening your data',
                ),
              ),
      ),
    );
  }
}
