import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';

/// Shown for a moment while settings load, before the router knows whether
/// to open onboarding or the app. Deliberately plain, so there is no flash
/// of either screen. Shows an error with a retry if settings cannot load.
class StartupScreen extends ConsumerWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider);
    return AppScaffold(
      body: settings.hasError && !settings.hasValue
          ? EmptyState(
              icon: AppIcons.warningOctagon,
              title: 'Trakki could not open your data',
              message: 'Your data is still on this phone. Try again.',
              actionLabel: 'Try again',
              onAction: () => ref.invalidate(settingsStreamProvider),
            )
          : const Center(
              child: SizedBox.square(
                dimension: AppIconSize.standard,
                child: CircularProgressIndicator(
                  strokeWidth: AppStroke.thin,
                  semanticsLabel: 'Loading',
                ),
              ),
            ),
    );
  }
}
