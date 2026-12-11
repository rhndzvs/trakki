import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/plan_month_views_provider.dart';
import '../../../data/providers/plan_providers.dart';
import '../../../data/providers/today_provider.dart';
import '../../../domain/plan/plan_domain.dart';

/// Totals and chart series over the dashboard range (the whole plan when
/// it has an end date). Updates whenever the plan, month inputs or entries
/// change. Null data before setup.
final dashboardSummaryProvider = Provider<AsyncValue<PlanSummary?>>((ref) {
  final plan = ref.watch(planProvider);
  final views = ref.watch(planMonthViewsProvider);
  if (plan.hasError) return AsyncValue.error(plan.error!, plan.stackTrace!);
  if (!plan.hasValue) return const AsyncValue.loading();
  final p = plan.requireValue;
  if (p == null) return const AsyncValue.data(null);
  final range = dashboardRange(p, ref.watch(todayProvider));
  return views.whenData((v) => summarizePlan(range: range, views: v));
});
