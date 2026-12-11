import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/plan/plan_domain.dart';
import 'repository_providers.dart';

/// The one active plan; null before setup is completed.
final planProvider = StreamProvider<Plan?>(
  (ref) => ref.watch(planRepositoryProvider).watchActive(),
);

/// A plan's categories (archived ones included), in position order.
final planCategoriesProvider = StreamProvider.family<List<Category>, String>(
  (ref, planId) => ref.watch(categoryRepositoryProvider).watchAll(planId),
);

/// A plan's stored months, oldest first.
final planMonthsProvider = StreamProvider.family<List<PlanMonth>, String>(
  (ref, planId) => ref.watch(planMonthRepositoryProvider).watchAll(planId),
);

/// Every live entry, newest first.
final planEntriesProvider = StreamProvider<List<PlanEntry>>(
  (ref) => ref.watch(planEntryRepositoryProvider).watchAll(),
);

/// The active plan with its categories.
class PlanData {
  const PlanData(this.plan, this.categories);

  final Plan plan;

  /// Archived ones included, in position order.
  final List<Category> categories;

  /// The categories that count this month: not deleted, not yet archived.
  List<Category> activeOn(DateTime today) =>
      activeCategories(categories, MonthRef.of(today));
}

/// The plan and its categories; data null before setup.
final planDataProvider = Provider<AsyncValue<PlanData?>>((ref) {
  final plan = ref.watch(planProvider);
  if (plan.hasError) return AsyncValue.error(plan.error!, plan.stackTrace!);
  if (!plan.hasValue) return const AsyncValue.loading();
  final p = plan.requireValue;
  if (p == null) return const AsyncValue.data(null);
  return ref
      .watch(planCategoriesProvider(p.id))
      .whenData((categories) => PlanData(p, categories));
});
