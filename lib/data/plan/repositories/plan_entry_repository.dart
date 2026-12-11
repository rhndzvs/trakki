import 'package:drift/drift.dart';

import '../../../domain/plan/plan_domain.dart';
import '../../app_database.dart';
import '../live_rows.dart';
import '../plan_mappers.dart';
import '../write_checks.dart';

/// Itemized entries.
abstract interface class PlanEntryRepository {
  /// Every live entry, newest first.
  Stream<List<PlanEntry>> watchAll();

  /// Adds an entry to [monthId] in [categoryId]. Throws [ArgumentError] when
  /// it isn't valid or the category isn't part of that month.
  Future<PlanEntry> add({
    required String monthId,
    required String categoryId,
    required DateTime date,
    required String note,
    required int amount,
  });

  /// Soft-deletes an entry.
  Future<void> delete(String entryId);

  /// Undoes [delete]: the entry comes back with the same id.
  Future<void> restore(String entryId);
}

class DriftPlanEntryRepository implements PlanEntryRepository {
  DriftPlanEntryRepository(this._db, {required this.ids, required this.clock});

  final AppDatabase _db;
  final IdGenerator ids;
  final Clock clock;

  @override
  Stream<List<PlanEntry>> watchAll() =>
      (_db.select(_db.planEntriesTable).live()..orderBy([
            (e) => OrderingTerm.desc(e.date),
            (e) => OrderingTerm.desc(e.createdAt),
          ]))
          .watch()
          .map((rows) => [for (final r in rows) r.toDomain()]);

  @override
  Future<PlanEntry> add({
    required String monthId,
    required String categoryId,
    required DateTime date,
    required String note,
    required int amount,
  }) => _db.transaction(() async {
    final monthRow =
        await (_db.select(_db.planMonthsTable).live()
              ..where((m) => m.id.equals(monthId)))
            .getSingleOrNull();
    final categoryRow =
        await (_db.select(_db.categoriesTable).live()
              ..where((c) => c.id.equals(categoryId)))
            .getSingleOrNull();
    if (monthRow == null || categoryRow == null) {
      throw ArgumentError('No live month $monthId or category $categoryId');
    }
    final inputs =
        await (_db.select(_db.monthCategoriesTable).live()
              ..where((i) => i.monthId.equals(monthId)))
            .get();
    final month = monthRow.toDomain([for (final i in inputs) i.toDomain()]);

    final now = clock.nowMillis;
    final entry = PlanEntry(
      id: ids.newId(),
      monthId: monthId,
      categoryId: categoryId,
      date: date,
      note: note,
      amount: amount,
      createdAt: now,
      updatedAt: now,
    );
    checkEntry(entry, category: categoryRow.toDomain(), month: month);
    await _db.into(_db.planEntriesTable).insert(entryCompanion(entry));
    return entry;
  });

  Future<void> _setDeleted(String entryId, int? deletedAt) async {
    final count =
        await (_db.update(
          _db.planEntriesTable,
        )..where((e) => e.id.equals(entryId))).write(
          PlanEntriesTableCompanion(
            updatedAt: Value(clock.nowMillis),
            deletedAt: Value(deletedAt),
          ),
        );
    if (count == 0) throw StateError('No entry $entryId');
  }

  @override
  Future<void> delete(String entryId) => _setDeleted(entryId, clock.nowMillis);

  @override
  Future<void> restore(String entryId) => _setDeleted(entryId, null);
}
