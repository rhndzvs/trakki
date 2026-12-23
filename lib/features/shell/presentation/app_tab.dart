import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/display/app_icons.dart';

/// The four bottom navigation tabs (DESIGN.md section 9), in order.
enum AppTab {
  /// Shown to the user as "Home". The code keeps its first name.
  overview(
    '/overview',
    'Home',
    AppIcons.house,
    AppIcons.houseFill,
    showsAddButton: true,
  ),
  budget(
    '/budget',
    'Budget',
    AppIcons.wallet,
    AppIcons.walletFill,
    showsAddButton: true,
  ),
  activity(
    '/activity',
    'Activity',
    AppIcons.receipt,
    AppIcons.receiptFill,
    showsAddButton: true,
  ),
  settings(
    '/settings',
    'Settings',
    AppIcons.gearSix,
    AppIcons.gearSixFill,
    showsAddButton: false,
  );

  const AppTab(
    this.path,
    this.label,
    this.icon,
    this.activeIcon, {
    required this.showsAddButton,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool showsAddButton;

  /// The tab for a location such as `/budget`. Unknown paths fall back to
  /// [overview].
  static AppTab forLocation(String location) => values.firstWhere(
    (tab) => location == tab.path || location.startsWith('${tab.path}/'),
    orElse: () => overview,
  );
}
