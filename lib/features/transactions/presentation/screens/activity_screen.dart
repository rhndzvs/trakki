import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';

/// Placeholder until the transaction list is built.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Activity',
      body: EmptyState(
        icon: AppIcons.receipt,
        title: 'No transactions yet',
        message: 'Everything you log will show up here, grouped by day.',
      ),
    );
  }
}
