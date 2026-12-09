import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/empty_state.dart';

/// Placeholder until the dashboard is built.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: EmptyState(
        icon: Icons.insights_outlined,
        message:
            'Totals and charts for your whole internship will appear here '
            'soon. For now, plan each month in Months.',
        actionLabel: 'Go to Months',
        onAction: () => context.go(AppRoutes.months),
      ),
    );
  }
}
