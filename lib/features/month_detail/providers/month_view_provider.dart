import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/plan_month_views_provider.dart';
import '../../../domain/plan/plan_domain.dart';

/// One month's view by id; null when the month does not exist.
final monthViewProvider = Provider.family<AsyncValue<PlanMonthView?>, String>((
  ref,
  monthId,
) {
  return ref
      .watch(planMonthViewsProvider)
      .whenData(
        (views) => views.where((v) => v.month.id == monthId).firstOrNull,
      );
});
