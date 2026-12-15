import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/clock.dart';
import '../../domain/models/period_income.dart';
import '../../domain/repositories/period_income_repository.dart';
import '../../domain/validators/input_validators.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalPeriodIncomeRepository implements PeriodIncomeRepository {
  LocalPeriodIncomeRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $PeriodIncomeTableTable get _table => _db.periodIncomeTable;

  SimpleSelectStatement<$PeriodIncomeTableTable, PeriodIncomeRow> _liveEntry(
    String periodKey,
    String incomeSourceId,
  ) => _db.select(_table)
    ..where(
      (t) =>
          t.deletedAt.isNull() &
          t.periodKey.equals(periodKey) &
          t.incomeSourceId.equals(incomeSourceId),
    );

  @override
  Stream<List<PeriodIncome>> watchForPeriod(String periodKey) =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull() & t.periodKey.equals(periodKey))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<PeriodIncome> setUnits(
    String periodKey,
    String incomeSourceId,
    int? units,
  ) {
    InputValidators.ensure(InputValidators.units(units));
    return _db.transaction(() async {
      final now = _clock().toUtc();
      final existing = await _liveEntry(
        periodKey,
        incomeSourceId,
      ).getSingleOrNull();
      if (existing != null) {
        await (_db.update(
          _table,
        )..where((t) => t.id.equals(existing.id))).write(
          PeriodIncomeTableCompanion(
            units: Value(units),
            updatedAt: Value(now),
          ),
        );
        return existing.copyWith(units: Value(units)).toDomain();
      }
      final row = await _db
          .into(_table)
          .insertReturning(
            PeriodIncomeTableCompanion.insert(
              id: _uuid.v4(),
              createdAt: now,
              updatedAt: now,
              periodKey: periodKey,
              incomeSourceId: incomeSourceId,
              units: Value(units),
            ),
          );
      return row.toDomain();
    });
  }

  @override
  Future<void> remove(String periodKey, String incomeSourceId) async {
    final now = _clock().toUtc();
    await (_db.update(_table)..where(
          (t) =>
              t.deletedAt.isNull() &
              t.periodKey.equals(periodKey) &
              t.incomeSourceId.equals(incomeSourceId),
        ))
        .write(
          PeriodIncomeTableCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }
}
