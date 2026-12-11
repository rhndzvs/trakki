import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_topic.dart';
import '../../../data/providers/plan_providers.dart';
import '../../../data/providers/today_provider.dart';
import 'backup_rows.dart';
import 'reset_row.dart';
import 'settings_group.dart';
import 'settings_row.dart';
import 'settings_summaries.dart';

/// Settings as labeled groups of rows. Internship rows open an editor for
/// that part; Data rows back up, restore or reset; App replays the intro.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _icons = {
    SettingsTopic.dates: Icons.date_range_rounded,
    SettingsTopic.dailyRate: Icons.payments_rounded,
    SettingsTopic.commute: Icons.directions_bus_rounded,
    SettingsTopic.split: Icons.donut_large_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(planDataProvider).value;
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          // A short page: a plain column, so every row is built and reachable.
          : SingleChildScrollView(
              padding: ContentWidth.padding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsGroup(
                    title: 'Internship',
                    children: [
                      for (final topic in SettingsTopic.values)
                        SettingsRow(
                          icon: _icons[topic]!,
                          title: topic.title,
                          subtitle: SettingsSummaries.of(
                            topic,
                            data.plan,
                            data.activeOn(today),
                          ),
                          onTap: () =>
                              context.push(AppRoutes.settingsTopic(topic.name)),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SettingsGroup(
                    title: 'Data',
                    footer:
                        'Backup files stay where you save them. Trakki never '
                        'uploads them.',
                    children: [BackupRows(), ResetRow()],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SettingsGroup(
                    title: 'App',
                    children: [
                      SettingsRow(
                        icon: Icons.replay_rounded,
                        title: 'Replay intro',
                        subtitle: 'See the short tour of Trakki again',
                        onTap: () => context.push(AppRoutes.intro),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
