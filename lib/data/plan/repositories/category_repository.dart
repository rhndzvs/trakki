import 'package:drift/drift.dart';

import '../../../domain/plan/plan_domain.dart';
import '../../app_database.dart';
import '../live_rows.dart';
import '../plan_mappers.dart';
import '../write_checks.dart';
import 'plan_month_repository.dart';

/// A plan's categories.
abstract interface class CategoryRepository {
  /// Every category of [planId] that is not deleted, archived ones included,
  /// in position order.
  Stream<List<Category>> watchAll(String planId);

  Future<List<Category>> getAll(String planId);

  /// Adds a category after the others. It joins the current month and later
  /// months (CLAUDE.md). Throws [ArgumentError] when [draft] or the
  /// resulting list of categories is not valid.
  Future<Category> add(String planId, CategoryDraft draft);

  /// Saves a changed name, color, icon, position or value. The kind can't
  /// change.
  Future<Category> update(Category category);

  /// Removes a category by the archive rule in CLAUDE.md and returns what
  /// was done. Savings is never removed ([CannotRemoveSavings], nothing
  /// changes). Throws [StateError] when fewer than 2 categories would be
  /// left.
  Future<CategoryRemoval> remove(String categoryId);
}

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db, {required this.ids, required this.clock})
    : _months = DriftPlanMonthRepository(_db, ids: ids, clock: clock);

  final AppDatabase _db;
  final IdGenerator ids;
  final Clock clock;
  final DriftPlanMonthRepository _months;

  MonthRef get _current => MonthRef.of(clock.today);

  SimpleSelectStatement<$CategoriesTableTable, CategoryRow> _query(
    String planId,
  ) => _db.select(_db.categoriesTable).live()
    ..where((c) => c.planId.equals(planId))
    ..orderBy([(c) => OrderingTerm.asc(c.position)]);

  @override
  Stream<List<Category>> watchAll(String planId) =>
      _query(planId)
          .watch()
          .map((rows) => [for (final r in rows) r.toDomain()]);

  @override
  Future<List<Category>> getAll(String planId) async => [
    for (final r in await _query(planId).get()) r.toDomain(),
  ];

  Future<Category> _get(String id) async {
    final row =
        await (_db.select(_db.categoriesTable).live()
              ..where((c) => c.id.equals(id)))
            .getSingleOrNull();
    if (row == null) throw StateError('No live category $id');
    return row.toDomain();
  }

  @override
  Future<Category> add(String planId, CategoryDraft draft) async {
    final rule = draft.toRule();
    if (rule == null) {
      throw ArgumentError('Invalid category: ${draft.problems}');
    }
    return _db.transaction(() async {
      final all = await getAll(planId);
      final now = clock.nowMillis;
      final category = Category(
        id: ids.newId(),
        planId: planId,
        name: draft.name.trim(),
        colorKey: draft.colorKey,
        iconKey: draft.iconKey,
        position:
            all.fold(-1, (max, c) => c.position > max ? c.position : max) + 1,
        rule: rule,
        createdAt: now,
        updatedAt: now,
      );
      checkCategoryList([...activeCategories(all, _current), category]);
      await _db.into(_db.categoriesTable).insert(categoryCompanion(category));
      for (final m in monthsForNewCategory(
        await _months.getAll(planId),
        _current,
      )) {
        await insertOrReviveInput(
          _db,
          defaultCategoryInput(
            category: category,
            monthId: m.id,
            id: ids.newId(),
            now: now,
          ),
        );
      }
      return category;
    });
  }

  @override
  Future<Category> update(Category category) async {
    checkCategory(category);
    return _db.transaction(() async {
      final stored = await _get(category.id);
      if (stored.kind != category.kind) {
        throw ArgumentError('A category\'s kind can\'t change');
      }
      final saved = category.copyWith(
        name: category.name.trim(),
        updatedAt: clock.nowMillis,
      );
      final all = await getAll(category.planId);
      checkCategoryList([
        for (final c in activeCategories(all, _current))
          c.id == saved.id ? saved : c,
      ]);
      await (_db.update(
        _db.categoriesTable,
      )..where((c) => c.id.equals(category.id))).write(
        categoryCompanion(saved).copyWith(createdAt: Value(stored.createdAt)),
      );
      return saved;
    });
  }

  @override
  Future<CategoryRemoval> remove(String categoryId) =>
      _db.transaction(() async {
        final category = await _get(categoryId);
        final months = await _months.getAll(category.planId);
        final entries =
            await (_db.select(_db.planEntriesTable).live()
                  ..where((e) => e.categoryId.equals(categoryId)))
                .get();
        final removal = planCategoryRemoval(
          category: category,
          months: months,
          entries: [for (final e in entries) e.toDomain()],
          current: _current,
        );
        if (removal is CannotRemoveSavings) return removal;

        final others = activeCategories(
          await getAll(category.planId),
          _current,
        ).where((c) => c.id != categoryId);
        if (others.length < minCategories) {
          throw StateError('A plan needs at least $minCategories categories');
        }

        final now = clock.nowMillis;
        final from = switch (removal) {
          ArchiveCategory(:final from) => from,
          _ => null,
        };
        await (_db.update(
          _db.categoriesTable,
        )..where((c) => c.id.equals(categoryId))).write(
          CategoriesTableCompanion(
            updatedAt: Value(now),
            archivedFrom: from == null ? const Value.absent() : Value(from.key),
            deletedAt: from == null ? Value(now) : const Value.absent(),
          ),
        );
        // A deleted category leaves every month; an archived one leaves the
        // months from its archive month on.
        final leaving = from == null
            ? months.where((m) => m.inputFor(categoryId) != null)
            : monthsLosingCategory(months, categoryId, from);
        for (final m in leaving) {
          await (_db.update(
            _db.monthCategoriesTable,
          )..where((i) => i.id.equals(m.inputFor(categoryId)!.id))).write(
            MonthCategoriesTableCompanion(
              updatedAt: Value(now),
              deletedAt: Value(now),
            ),
          );
        }
        return removal;
      });
}
