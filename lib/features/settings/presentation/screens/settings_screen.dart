import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';

/// Placeholder until Settings is built.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Settings',
      body: EmptyState(
        icon: AppIcons.gearSix,
        title: 'Settings are on their way',
        message: 'Categories, income sources, and preferences will live here.',
      ),
    );
  }
}
