import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';

/// Placeholder until the dashboard is built.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Overview',
      body: EmptyState(
        icon: AppIcons.chartPieSlice,
        title: 'Your overview is on its way',
        message: 'Totals and charts for your money will show up here.',
      ),
    );
  }
}
