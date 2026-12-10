import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_form.dart';
import '../../../core/widgets/settings_topic.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/settings_provider.dart';

/// Edits one part of the settings. Saving returns to the Settings list.
class SettingsEditorScreen extends ConsumerWidget {
  const SettingsEditorScreen({super.key, required this.topic});

  final SettingsTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: ContentWidth.padding(context),
              child: SettingsForm(
                // A new form when settings change underneath it, for
                // example after importing a backup.
                key: ObjectKey(settings),
                topic: topic,
                initial: settings,
                submitLabel: 'Save changes',
                isEditing: true,
                onSubmit: (updated) async {
                  await ref.read(settingsRepositoryProvider).save(updated);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings saved.')),
                  );
                  context.pop();
                },
              ),
            ),
    );
  }
}
