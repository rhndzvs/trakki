import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/clock.dart';
import '../../domain/models/period_budget.dart';
import '../../domain/repositories/period_budget_repository.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalPeriodBudgetRepository implements PeriodBudgetRepository {
  LocalPeriodBudgetRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $PeriodBudgetsTableTable get _table => _db.periodBudgetsTable;

  SimpleSelectStatement<$PeriodBudgetsTableTable, PeriodBudgetRow> _live(
    String periodKey,
  ) =>
      _db.select(_table)
        ..where((t) => t.deletedAt.isNull() & t.periodKey.equals(periodKey));

  /// In a database transaction so two quick reads cannot create two rows.
  Future<PeriodBudgetRow> _ensureRow(String periodKey) =>
      _db.transaction(() async {
        final existing = await _live(periodKey).getSingleOrNull();
        if (existing != null) {
          return existing;
        }
        final now = _clock().toUtc();
        return _db
            .into(_table)
            .insertReturning(
              PeriodBudgetsTableCompanion.insert(
                id: _uuid.v4(),
                createdAt: now,
                updatedAt: now,
                periodKey: periodKey,
                addUnallocatedToSavings: const Value(true),
              ),
            );
      });

  @override
  Future<PeriodBudget> getOrCreate(String periodKey) async =>
      (await _ensureRow(periodKey)).toDomain();

  @override
  Stream<PeriodBudget> watch(String periodKey) async* {
    await _ensureRow(periodKey);
    yield* _live(periodKey).watchSingle().map((row) => row.toDomain());
  }

  @override
  Stream<List<PeriodBudget>> watchInKeyRange(String fromKey, String toKey) =>
      (_db.select(_table)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.periodKey.isBetweenValues(fromKey, toKey),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.periodKey),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<void> setAddUnallocatedToSavings(String periodKey, bool value) async {
    final row = await _ensureRow(periodKey);
    await (_db.update(_table)..where((t) => t.id.equals(row.id))).write(
      PeriodBudgetsTableCompanion(
        addUnallocatedToSavings: Value(value),
        updatedAt: Value(_clock().toUtc()),
      ),
    );
  }
}
