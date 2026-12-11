import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/plan/plan_domain.dart';
import 'plan_providers.dart';

/// Calculated results for every stored month, oldest first. Updates live
/// when the plan, its categories, month inputs or entries change. Empty
/// before setup.
final planMonthViewsProvider = Provider<AsyncValue<List<PlanMonthView>>>((ref) {
  final data = ref.watch(planDataProvider);
  if (data.hasError) return AsyncValue.error(data.error!, data.stackTrace!);
  if (!data.hasValue) return const AsyncValue.loading();
  final d = data.requireValue;
  if (d == null) return const AsyncValue.data([]);

  final months = ref.watch(planMonthsProvider(d.plan.id));
  final entries = ref.watch(planEntriesProvider);
  for (final source in [months, entries]) {
    if (source.hasError) {
      return AsyncValue.error(source.error!, source.stackTrace!);
    }
  }
  if (!months.hasValue || !entries.hasValue) return const AsyncValue.loading();

  return AsyncValue.data([
    for (final m in months.requireValue)
      buildPlanMonthView(
        plan: d.plan,
        categories: d.categories,
        month: m,
        entries: entries.requireValue,
      ),
  ]);
});
