import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_form.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/settings_provider.dart';
import 'backup_section.dart';
import 'intro_section.dart';
import 'reset_section.dart';

/// Edit the internship dates, commute costs and defaults for new months;
/// back up, restore or reset all data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        titleSpacing: ContentWidth.titleSpacing(context),
      ),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: ContentWidth.padding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsForm(
                    // A new form when settings change underneath it, for
                    // example after importing a backup.
                    key: ObjectKey(settings),
                    initial: settings,
                    submitLabel: 'Save changes',
                    isEditing: true,
                    onSubmit: (updated) async {
                      await ref.read(settingsRepositoryProvider).save(updated);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Settings saved.')),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const IntroSection(),
                  const SizedBox(height: AppSpacing.lg),
                  const BackupSection(),
                  const SizedBox(height: AppSpacing.lg),
                  const ResetSection(),
                ],
              ),
            ),
    );
  }
}
