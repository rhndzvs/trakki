import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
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

  /// The amount a new entry starts with: the source's latest earlier period
  /// (`YYYY-MM` keys sort as text), otherwise the source's current amount.
  Future<int> _defaultAmountMinor(
    String periodKey,
    String incomeSourceId,
  ) async {
    final previous =
        await (_db.select(_table)
              ..where(
                (t) =>
                    t.deletedAt.isNull() &
                    t.incomeSourceId.equals(incomeSourceId) &
                    t.periodKey.isSmallerThanValue(periodKey),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.periodKey),
                (t) => OrderingTerm.desc(t.updatedAt),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (previous != null) {
      return previous.amountMinor;
    }
    final source =
        await (_db.select(
              _db.incomeSourcesTable,
            )..where((t) => t.id.equals(incomeSourceId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (source == null) {
      throw StateError('No income source with id $incomeSourceId');
    }
    return source.amountMinor;
  }

  Future<PeriodIncomeRow> _insert({
    required String periodKey,
    required String incomeSourceId,
    required int amountMinor,
    int? units,
  }) {
    final now = _clock().toUtc();
    return _db
        .into(_table)
        .insertReturning(
          PeriodIncomeTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            periodKey: periodKey,
            incomeSourceId: incomeSourceId,
            amountMinor: amountMinor,
            units: Value(units),
          ),
        );
  }

  Future<void> _update(String id, PeriodIncomeTableCompanion changes) =>
      (_db.update(_table)..where((t) => t.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(_clock().toUtc())),
      );

  @override
  Future<List<PeriodIncome>> ensurePeriod(
    String periodKey,
  ) => _db.transaction(() async {
    final sources =
        await (_db.select(_db.incomeSourcesTable)
              ..where((t) => t.deletedAt.isNull() & t.archived.equals(false))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    final created = <PeriodIncome>[];
    for (final source in sources) {
      final existing = await _liveEntry(periodKey, source.id).getSingleOrNull();
      if (existing != null) {
        continue;
      }
      final row = await _insert(
        periodKey: periodKey,
        incomeSourceId: source.id,
        amountMinor: await _defaultAmountMinor(periodKey, source.id),
      );
      created.add(row.toDomain());
    }
    return created;
  });

  @override
  Future<PeriodIncome> setAmount(
    String periodKey,
    String incomeSourceId,
    Money amount,
  ) {
    InputValidators.ensure(InputValidators.nonNegativeAmount(amount));
    return _db.transaction(() async {
      final existing = await _liveEntry(
        periodKey,
        incomeSourceId,
      ).getSingleOrNull();
      if (existing != null) {
        await _update(
          existing.id,
          PeriodIncomeTableCompanion(amountMinor: Value(amount.minor)),
        );
        return existing.copyWith(amountMinor: amount.minor).toDomain();
      }
      final row = await _insert(
        periodKey: periodKey,
        incomeSourceId: incomeSourceId,
        amountMinor: amount.minor,
      );
      return row.toDomain();
    });
  }

  @override
  Future<PeriodIncome> setUnits(
    String periodKey,
    String incomeSourceId,
    int? units,
  ) {
    InputValidators.ensure(InputValidators.units(units));
    return _db.transaction(() async {
      final existing = await _liveEntry(
        periodKey,
        incomeSourceId,
      ).getSingleOrNull();
      if (existing != null) {
        await _update(
          existing.id,
          PeriodIncomeTableCompanion(units: Value(units)),
        );
        return existing.copyWith(units: Value(units)).toDomain();
      }
      final row = await _insert(
        periodKey: periodKey,
        incomeSourceId: incomeSourceId,
        amountMinor: await _defaultAmountMinor(periodKey, incomeSourceId),
        units: units,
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
