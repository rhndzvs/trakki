import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/app_theme_mode.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/inputs/app_segmented_control.dart';

/// Settings, Appearance: follow the phone, or always light or dark
/// (DESIGN.md section 10). Saving it changes the whole app, because
/// `TrakkiApp` reads the theme from the saved settings.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({required this.selected, super.key});

  final AppThemeMode selected;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    AppThemeMode mode,
  ) async {
    if (mode == selected) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(settingsRepositoryProvider).update(themeMode: mode);
    } on Object catch (error) {
      debugPrint('Saving the appearance failed: $error');
      AppSnackbar.showOn(messenger, "We couldn't save that. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      const SectionHeader(title: 'Appearance'),
      const SizedBox(height: AppSpacing.sm),
      AppCard(
        // Less than other cards, so the labels stay readable on a small phone
        // with large text.
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: AppSegmentedControl<AppThemeMode>(
          segments: const [
            AppSegment(value: AppThemeMode.system, label: 'System'),
            AppSegment(value: AppThemeMode.light, label: 'Light'),
            AppSegment(value: AppThemeMode.dark, label: 'Dark'),
          ],
          selected: selected,
          onChanged: (mode) => _save(context, ref, mode),
        ),
      ),
    ],
  );
}
