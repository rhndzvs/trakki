import 'package:material_ui/material_ui.dart';

import '../../domain/budget_category.dart';
import 'app_colors.dart';

/// The fixed DESIGN.md color for each category.
extension CategoryColor on BudgetCategory {
  Color get color => switch (this) {
    BudgetCategory.commute => AppColors.commute,
    BudgetCategory.savings => AppColors.savings,
    BudgetCategory.wants => AppColors.wants,
    BudgetCategory.familySupport => AppColors.familySupport,
  };
}
