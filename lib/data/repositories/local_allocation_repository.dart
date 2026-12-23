import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../domain/models/allocation.dart';
import '../../domain/models/category.dart';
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

  /// The category's default rate, or null when it is not rate × quantity
  /// (only those categories ever store a rate).
  Future<({bool isRate, int? defaultRate})> _rateInfo(String categoryId) async {
    final category = await (_db.select(
      _db.categoriesTable,
    )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
    final isRate =
        category?.kind == categoryKindToDb[CategoryKind.rateQuantity];
    return (
      isRate: isRate,
      defaultRate: isRate ? category!.unitRateMinor : null,
    );
  }

  @override
  Future<Allocation> set({
    required String periodKey,
    required String categoryId,
    required AllocationMode mode,
    required int value,
    Money? unitRate,
  }) {
    InputValidators.ensure(InputValidators.allocationValue(mode, value));
    if (unitRate != null) {
      InputValidators.ensure(InputValidators.nonNegativeAmount(unitRate));
    }
    return _db.transaction(() async {
      final now = _clock().toUtc();
      final existing = await _live(periodKey, categoryId);
      final info = await _rateInfo(categoryId);
      // Given rate, else the row's own, else the category default.
      final rate = info.isRate
          ? unitRate?.minor ?? existing?.unitRateMinor ?? info.defaultRate
          : null;
      if (existing != null) {
        final changes = AllocationsTableCompanion(
          mode: Value(allocationModeToDb[mode]!),
          value: Value(value),
          unitRateMinor: Value(rate),
          updatedAt: Value(now),
        );
        await (_db.update(
          _table,
        )..where((t) => t.id.equals(existing.id))).write(changes);
        return existing
            .copyWith(
              mode: allocationModeToDb[mode],
              value: value,
              unitRateMinor: Value(rate),
            )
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
              unitRateMinor: Value(rate),
            ),
          );
      return row.toDomain();
    });
  }

  @override
  Future<void> setUnitRate(String periodKey, String categoryId, Money rate) {
    InputValidators.ensure(InputValidators.nonNegativeAmount(rate));
    return _db.transaction(() async {
      final now = _clock().toUtc();
      final existing = await _live(periodKey, categoryId);
      if (existing != null) {
        await (_db.update(
          _table,
        )..where((t) => t.id.equals(existing.id))).write(
          AllocationsTableCompanion(
            unitRateMinor: Value(rate.minor),
            updatedAt: Value(now),
          ),
        );
        return;
      }
      // No plan yet: record the price with a ₱0 fixed plan, so nothing is
      // planned for the user (see the interface).
      await _db
          .into(_table)
          .insert(
            AllocationsTableCompanion.insert(
              id: _uuid.v4(),
              createdAt: now,
              updatedAt: now,
              periodKey: periodKey,
              categoryId: categoryId,
              mode: allocationModeToDb[AllocationMode.fixed]!,
              value: 0,
              unitRateMinor: Value(rate.minor),
            ),
          );
    });
  }

  @override
  Future<void> setUnits(String periodKey, String categoryId, int? units) async {
    InputValidators.ensure(InputValidators.units(units));
    final count =
        await (_db.update(
          _table,
        )..where((t) => _liveIn(t, periodKey, categoryId))).write(
          AllocationsTableCompanion(
            units: Value(units),
            updatedAt: Value(_clock().toUtc()),
          ),
        );
    if (count == 0) {
      throw StateError('No allocation for $categoryId in $periodKey');
    }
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
                .map((r) => (r.readTable(_table), r.readTable(categories)))
                .get();

        final now = _clock().toUtc();
        await _db.batch((batch) {
          batch.insertAll(_table, [
            for (final (source, category) in sources)
              AllocationsTableCompanion.insert(
                id: _uuid.v4(),
                createdAt: now,
                updatedAt: now,
                periodKey: toPeriodKey,
                categoryId: source.categoryId,
                mode: source.mode,
                value: source.value,
                // Quantities (onsite days) change every period, so the user
                // enters them fresh.
                units: const Value(null),
                // The price carries over: a new period starts from the last
                // rate the user set, not from the category default.
                unitRateMinor: Value(
                  category.kind == categoryKindToDb[CategoryKind.rateQuantity]
                      ? source.unitRateMinor ?? category.unitRateMinor
                      : null,
                ),
              ),
          ]);
        });
        return sources.length;
      });
}
