import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';

/// Placeholder until the Budget screen is built.
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      title: 'Budget',
      body: EmptyState(
        icon: AppIcons.wallet,
        title: 'Your budget is on its way',
        message:
            'Your income, categories, and plan for the month will show '
            'up here.',
      ),
    );
  }
}
