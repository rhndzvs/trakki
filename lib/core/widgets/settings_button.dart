import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router/app_routes.dart';

/// Gear in the app bar that opens Settings over the current screen.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.push(AppRoutes.settings),
      tooltip: 'Settings',
      icon: const Icon(Icons.settings_rounded),
    );
  }
}
