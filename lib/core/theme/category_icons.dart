import 'package:material_ui/material_ui.dart';

import '../../domain/budget_category.dart';

/// The one DESIGN.md icon for each category, used everywhere.
extension CategoryIcon on BudgetCategory {
  IconData get icon => switch (this) {
    BudgetCategory.commute => Icons.directions_bus_rounded,
    BudgetCategory.savings => Icons.savings_rounded,
    BudgetCategory.wants => Icons.shopping_bag_rounded,
    BudgetCategory.familySupport => Icons.favorite_rounded,
  };
}
