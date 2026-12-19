import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../domain/models/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/validators/input_validators.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalCategoryRepository implements CategoryRepository {
  LocalCategoryRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $CategoriesTableTable get _table => _db.categoriesTable;

  SimpleSelectStatement<$CategoriesTableTable, CategoryRow> _live() =>
      _db.select(_table)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ]);

  @override
  Stream<List<Category>> watchActive() =>
      (_live()..where((t) => t.archived.equals(false))).watch().map(
        (rows) => rows.map((r) => r.toDomain()).toList(),
      );

  @override
  Stream<List<Category>> watchAll() =>
      _live().watch().map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<Category?> getById(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<Category> add({
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorKey,
    Money? unitRate,
    String? unitLabel,
  }) {
    InputValidators.ensure(InputValidators.name(name));
    return _db.transaction(() async {
      final next = await _nextSortOrder();
      final now = _clock().toUtc();
      final row = await _db
          .into(_table)
          .insertReturning(
            CategoriesTableCompanion.insert(
              id: _uuid.v4(),
              createdAt: now,
              updatedAt: now,
              name: name.trim(),
              kind: categoryKindToDb[kind]!,
              iconKey: iconKey,
              colorKey: colorKey,
              unitRateMinor: Value(unitRate?.minor),
              unitLabel: Value(unitLabel),
              sortOrder: next,
            ),
          );
      return row.toDomain();
    });
  }

  /// Updates one live row and stamps `updated_at`.
  Future<void> _write(String id, CategoriesTableCompanion changes) async {
    final count =
        await (_db.update(_table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_clock().toUtc())));
    if (count == 0) {
      throw StateError('No category with id $id');
    }
  }

  @override
  Future<void> rename(String id, String name) {
    InputValidators.ensure(InputValidators.name(name));
    return _write(id, CategoriesTableCompanion(name: Value(name.trim())));
  }

  @override
  Future<void> recolor(String id, String colorKey) =>
      _write(id, CategoriesTableCompanion(colorKey: Value(colorKey)));

  @override
  Future<void> changeIcon(String id, String iconKey) =>
      _write(id, CategoriesTableCompanion(iconKey: Value(iconKey)));

  @override
  Future<void> reorder(List<String> idsInOrder) => _db.transaction(() async {
    for (var i = 0; i < idsInOrder.length; i++) {
      await _write(
        idsInOrder[i],
        CategoriesTableCompanion(sortOrder: Value(i)),
      );
    }
  });

  @override
  Future<void> archive(String id) =>
      _write(id, const CategoriesTableCompanion(archived: Value(true)));

  @override
  Future<void> setDefaults(String id, {Money? unitRate, String? unitLabel}) {
    if (unitRate != null) {
      InputValidators.ensure(InputValidators.nonNegativeAmount(unitRate));
    }
    return _write(
      id,
      CategoriesTableCompanion(
        unitRateMinor: Value(unitRate?.minor),
        unitLabel: Value(unitLabel?.trim()),
      ),
    );
  }

  @override
  Future<void> unarchive(String id) => _db.transaction(() async {
    final next = await _nextSortOrder();
    await _write(
      id,
      CategoriesTableCompanion(
        archived: const Value(false),
        sortOrder: Value(next),
      ),
    );
  });

  /// One past the highest sort order among live categories.
  Future<int> _nextSortOrder() async {
    final maxOrder = _table.sortOrder.max();
    final current =
        await (_db.selectOnly(_table)
              ..addColumns([maxOrder])
              ..where(_table.deletedAt.isNull()))
            .map((r) => r.read(maxOrder))
            .getSingle();
    return (current ?? -1) + 1;
  }

  @override
  Future<void> delete(String id) =>
      _write(id, CategoriesTableCompanion(deletedAt: Value(_clock().toUtc())));
}
