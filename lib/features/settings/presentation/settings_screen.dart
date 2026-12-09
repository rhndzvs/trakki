import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/settings_form.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/settings_provider.dart';

/// Edit the internship dates, commute costs and defaults for new months.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: SettingsForm(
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
            ),
    );
  }
}
