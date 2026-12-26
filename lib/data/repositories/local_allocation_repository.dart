import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/clock.dart';
import '../../domain/models/allocation.dart';
import '../../domain/repositories/allocation_repository.dart';
import '../../domain/validators/input_validators.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalAllocationRepository implements AllocationRepository {
  LocalAllocationRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $AllocationsTableTable get _table => _db.allocationsTable;

  Expression<bool> _liveIn(
    $AllocationsTableTable t,
    String periodKey, [
    String? categoryId,
  ]) {
    final base = t.deletedAt.isNull() & t.periodKey.equals(periodKey);
    return categoryId == null ? base : base & t.categoryId.equals(categoryId);
  }

  @override
  Stream<List<Allocation>> watchForPeriod(String periodKey) =>
      (_db.select(_table)
            ..where((t) => _liveIn(t, periodKey))
            ..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Stream<List<Allocation>> watchInKeyRange(String fromKey, String toKey) =>
      (_db.select(_table)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.periodKey.isBetweenValues(fromKey, toKey),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.periodKey),
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Stream<List<Allocation>> watchAll() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.periodKey),
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  Future<AllocationRow?> _live(String periodKey, String categoryId) =>
      (_db.select(
        _table,
      )..where((t) => _liveIn(t, periodKey, categoryId))).getSingleOrNull();

  @override
  Future<Allocation> set({
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,
    required int value,
  }) {
    InputValidators.ensure(InputValidators.allocationValue(mode, value));
    return _db.transaction(() async {
      final now = _clock().toUtc();
      final existing = await _live(periodKey, categoryId);
      if (existing != null) {
        final changes = AllocationsTableCompanion(
          mode: Value(allocationModeToDb[mode]!),
          value: Value(value),
          updatedAt: Value(now),
        );
        await (_db.update(
          _table,
        )..where((t) => t.id.equals(existing.id))).write(changes);
        return existing
            .copyWith(mode: allocationModeToDb[mode], value: value)
            .toDomain();
      }
      final row = await _db
          .into(_table)
          .insertReturning(
            AllocationsTableCompanion.insert(
              id: _uuid.v4(),
              createdAt: now,
              updatedAt: now,
              periodKey: periodKey,
              categoryId: categoryId,
              mode: allocationModeToDb[mode]!,
              value: value,
            ),
          );
      return row.toDomain();
    });
  }

  @override
  Future<void> remove(String periodKey, String categoryId) async {
    final now = _clock().toUtc();
    await (_db.update(
      _table,
    )..where((t) => _liveIn(t, periodKey, categoryId))).write(
      AllocationsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Future<String?> findNearestPeriodWithAllocations(String periodKey) async {
    final categories = _db.categoriesTable;
    final keys =
        await (_db.selectOnly(_table, distinct: true)
              ..addColumns([_table.periodKey])
              ..join([
                innerJoin(
                  categories,
                  categories.id.equalsExp(_table.categoryId),
                  useColumns: false,
                ),
              ])
              ..where(
                _table.deletedAt.isNull() &
                    categories.deletedAt.isNull() &
                    categories.archived.equals(false),
              )
              ..orderBy([OrderingTerm.asc(_table.periodKey)]))
            .map((r) => r.read(_table.periodKey)!)
            .get();

    final target = _monthIndex(periodKey);
    String? best;
    int? bestDistance;
    for (final key in keys) {
      final distance = (_monthIndex(key) - target).abs();
      final closer = bestDistance == null || distance < bestDistance;
      // Same distance: the earlier period wins. Keys sort as text.
      final tieButEarlier =
          distance == bestDistance && key.compareTo(best!) < 0;
      if (closer || tieButEarlier) {
        best = key;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// `2026-11` → months since year 0, so distances are plain subtraction.
  static int _monthIndex(String periodKey) {
    final year = int.parse(periodKey.substring(0, 4));
    final month = int.parse(periodKey.substring(5, 7));
    return year * 12 + month - 1;
  }

  @override
  Future<int> copyAllocations(String fromPeriodKey, String toPeriodKey) =>
      _db.transaction(() async {
        final targetCount = _table.id.count();
        final existing =
            await (_db.selectOnly(_table)
                  ..addColumns([targetCount])
                  ..where(_liveIn(_table, toPeriodKey)))
                .map((r) => r.read(targetCount)!)
                .getSingle();
        if (existing > 0) {
          return 0;
        }

        final categories = _db.categoriesTable;
        final sources =
            await (_db.select(_table).join([
                    innerJoin(
                      categories,
                      categories.id.equalsExp(_table.categoryId),
                      useColumns: false,
                    ),
                  ])
                  ..where(
                    _liveIn(_table, fromPeriodKey) &
                        categories.deletedAt.isNull() &
                        categories.archived.equals(false),
                  )
                  ..orderBy([
                    OrderingTerm.asc(_table.createdAt),
                    OrderingTerm.asc(_table.id),
                  ]))
                .map((r) => r.readTable(_table))
                .get();

        final now = _clock().toUtc();
        await _db.batch((batch) {
          batch.insertAll(_table, [
            for (final source in sources)
              AllocationsTableCompanion.insert(
                id: _uuid.v4(),
                createdAt: now,
                updatedAt: now,
                periodKey: toPeriodKey,
                categoryId: source.categoryId,
                mode: source.mode,
                value: source.value,
              ),
          ]);
        });
        return sources.length;
      });
}
