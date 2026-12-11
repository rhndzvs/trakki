import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_controllers.dart';
import '../../../core/widgets/settings_form.dart';
import '../../../core/widgets/settings_topic.dart';
import '../../../data/providers/plan_providers.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/today_provider.dart';

/// Edits one part of the plan's settings. Saving returns to the Settings
/// list.
class SettingsEditorScreen extends ConsumerWidget {
  const SettingsEditorScreen({super.key, required this.topic});

  final SettingsTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(planDataProvider).value;
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: ContentWidth.padding(context),
              child: SettingsForm(
                // A new form when the plan changes underneath it, for
                // example after importing a backup.
                key: ObjectKey(data.plan),
                topic: topic,
                fields: () => SettingsControllers.forPlan(
                  data.plan,
                  data.activeOn(today),
                ),
                submitLabel: 'Save changes',
                isEditing: true,
                onSubmit: (fields) async {
                  final changed = fields.input.applyTo(
                    data.plan,
                    data.activeOn(today),
                  );
                  if (changed == null) throw StateError('Invalid settings');
                  await ref
                      .read(planSetupRepositoryProvider)
                      .save(
                        plan: changed.plan,
                        categories: changed.categories,
                        today: today,
                      );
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
