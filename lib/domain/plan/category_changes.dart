import 'category.dart';
import 'month_ref.dart';
import 'plan_entry.dart';
import 'plan_month.dart';
import 'sync_record.dart';

/// The months a newly added category joins: the current month and later.
/// Past months don't get it, so their history doesn't change.
List<PlanMonth> monthsForNewCategory(
  Iterable<PlanMonth> months,
  MonthRef current,
) => [
  for (final m in months)
    if (m.ref >= current) m,
];

/// What removing a category does.
sealed class CategoryRemoval {
  const CategoryRemoval();
}

/// It has no entries at all: mark it deleted.
final class DeleteCategory extends CategoryRemoval {
  const DeleteCategory();
}

/// It has entries: keep it in earlier months and take it out from [from]
/// on (its month inputs from [from] on are deleted).
final class ArchiveCategory extends CategoryRemoval {
  const ArchiveCategory(this.from);

  final MonthRef from;

  @override
  bool operator ==(Object other) =>
      other is ArchiveCategory && other.from == from;

  @override
  int get hashCode => from.hashCode;
}

/// Savings can never be removed.
final class CannotRemoveSavings extends CategoryRemoval {
  const CannotRemoveSavings();
}

/// Decides how to remove [category] on [current].
///
/// A category without entries is deleted. One with entries is archived from
/// the current month, or, when the current month or a later one already
/// has entries in it, from the month after the last such month, so no
/// entry ever disappears from its month's screen.
CategoryRemoval planCategoryRemoval({
  required Category category,
  required Iterable<PlanMonth> months,
  required Iterable<PlanEntry> entries,
  required MonthRef current,
}) {
  if (category.kind == CategoryKind.savings) return const CannotRemoveSavings();

  final refById = {for (final m in months) m.id: m.ref};
  final used = {
    for (final e in entries)
      if (e.categoryId == category.id && !e.isDeleted) ?refById[e.monthId],
  };
  if (used.isEmpty) return const DeleteCategory();

  final lastUsed = used
      .where((m) => m >= current)
      .fold<MonthRef?>(null, (last, m) => last == null || m > last ? m : last);
  return ArchiveCategory(lastUsed == null ? current : lastUsed + 1);
}

/// The months that lose [category] when it is archived from [from].
List<PlanMonth> monthsLosingCategory(
  Iterable<PlanMonth> months,
  String categoryId,
  MonthRef from,
) => [
  for (final m in months)
    if (m.ref >= from && m.inputFor(categoryId) != null) m,
];
