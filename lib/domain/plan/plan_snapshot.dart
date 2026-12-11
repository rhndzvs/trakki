import 'category.dart';
import 'plan.dart';
import 'plan_entry.dart';
import 'plan_month.dart';

/// Every live record of a plan, as written to and read from a backup.
/// Deleted records are never part of a snapshot.
class PlanSnapshot {
  const PlanSnapshot({
    required this.plan,
    required this.categories,
    required this.months,
    required this.entries,
  });

  final Plan plan;

  /// Archived categories included, in position order.
  final List<Category> categories;

  /// Oldest first, each with its live category inputs.
  final List<PlanMonth> months;
  final List<PlanEntry> entries;
}
