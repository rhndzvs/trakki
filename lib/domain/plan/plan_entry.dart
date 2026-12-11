import '../calendar.dart';
import 'category.dart';
import 'month_ref.dart';
import 'sync_record.dart';

/// One itemized record (date, note, amount) in a category. Amount is
/// centavos. Per-day categories never have entries.
class PlanEntry implements SyncRecord {
  PlanEntry({
    required this.id,
    required this.monthId,
    required this.categoryId,
    required DateTime date,
    required this.note,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  }) : date = dateOnly(date);

  @override
  final String id;
  final String monthId;
  final String categoryId;
  final DateTime date;
  final String note;
  final int amount;

  @override
  final int createdAt;
  @override
  final int updatedAt;
  @override
  final int? deletedAt;

  PlanEntry copyWith({int? updatedAt, int? Function()? deletedAt}) => PlanEntry(
    id: id,
    monthId: monthId,
    categoryId: categoryId,
    date: date,
    note: note,
    amount: amount,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );
}

const maxEntryNoteLength = 80;

enum EntryProblem {
  /// ₱0.00 or less records nothing.
  notPositive,

  /// Per-day actuals are computed, never typed.
  notItemized,

  /// The date is not in the entry's month.
  dateOutsideMonth,
  noteTooLong,
}

/// Checks [entry] for [category] in [month].
List<EntryProblem> validatePlanEntry(
  PlanEntry entry, {
  required Category category,
  required MonthRef month,
}) => [
  if (entry.amount <= 0) EntryProblem.notPositive,
  if (!category.kind.isItemized) EntryProblem.notItemized,
  if (MonthRef.of(entry.date) != month) EntryProblem.dateOutsideMonth,
  if (entry.note.length > maxEntryNoteLength) EntryProblem.noteTooLong,
];

/// Sum of live entry amounts for [categoryId].
int sumPlanEntries(Iterable<PlanEntry> entries, String categoryId) => entries
    .where((e) => e.categoryId == categoryId && !e.isDeleted)
    .fold(0, (sum, e) => sum + e.amount);
