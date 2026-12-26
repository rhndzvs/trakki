import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/income_source.dart';
import '../../domain/models/period_income.dart';
import '../../domain/repositories/period_income_repository.dart';
import '../../domain/validators/input_validators.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

/// An entry's amount and its `paydays` column.
typedef _Pay = ({int amountMinor, int? paydays});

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
            ..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Stream<List<PeriodIncome>> watchInKeyRange(String fromKey, String toKey) =>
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
  Stream<List<PeriodIncome>> watchAll() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.periodKey),
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Stream<String?> watchEarliestKey() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.periodKey)])
            ..limit(1))
          .watchSingleOrNull()
          .map((row) => row?.periodKey);

  /// The pay a new entry starts with: the source's latest earlier period
  /// (`YYYY-MM` keys sort as text), otherwise the source's current pay. Both
  /// parts come from the same place, or an old monthly amount could be paid
  /// twice. `PaydaySchedule` uses the same rule for a missing entry.
  Future<_Pay> _defaultPay(String periodKey, String incomeSourceId) async {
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
                (t) => OrderingTerm.desc(t.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (previous != null) {
      return (amountMinor: previous.amountMinor, paydays: previous.paydays);
    }
    final source = (await _source(incomeSourceId)).toDomain();
    return (
      amountMinor: source.amount.minor,
      paydays: source.payModel == PayModel.fixed
          ? _paydaysColumn(source.paydays.timesPaid)
          : null,
    );
  }

  /// Once is saved as null, like every row from before paydays, so rows that
  /// mean the same are the same.
  static int? _paydaysColumn(int timesPaid) =>
      timesPaid == 1 ? null : timesPaid;

  Future<IncomeSourceRow> _source(String incomeSourceId) async {
    final source =
        await (_db.select(
              _db.incomeSourcesTable,
            )..where((t) => t.id.equals(incomeSourceId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (source == null) {
      throw StateError('No income source with id $incomeSourceId');
    }
    return source;
  }

  /// A missing entry may only be created inside the source's first and last
  /// period, so a stray write can never add income the source never earned.
  Future<void> _ensureCovers(String periodKey, String incomeSourceId) async {
    if (!(await _source(incomeSourceId)).toDomain().covers(periodKey)) {
      throw const ValidationException(ValidationError.outsideSourcePeriods);
    }
  }

  Future<PeriodIncomeRow> _insert({
    required String periodKey,
    required String incomeSourceId,
    required _Pay pay,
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
            amountMinor: pay.amountMinor,
            paydays: Value(pay.paydays),
            units: Value(units),
          ),
        );
  }

  Future<void> _update(String id, PeriodIncomeTableCompanion changes) =>
      (_db.update(_table)..where((t) => t.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(_clock().toUtc())),
      );

  @override
  Future<List<PeriodIncome>> ensurePeriod(String periodKey) =>
      _db.transaction(() async {
        // Keys are YYYY-MM, so comparing the text compares the months.
        final sources =
            await (_db.select(_db.incomeSourcesTable)
                  ..where(
                    (t) =>
                        t.deletedAt.isNull() &
                        t.startsInPeriod.isSmallerOrEqualValue(periodKey) &
                        (t.endsInPeriod.isNull() |
                            t.endsInPeriod.isBiggerOrEqualValue(periodKey)),
                  )
                  ..orderBy([
                    (t) => OrderingTerm.asc(t.createdAt),
                    (t) => OrderingTerm.asc(t.id),
                  ]))
                .get();
        final created = <PeriodIncome>[];
        for (final source in sources) {
          final existing = await _liveEntry(
            periodKey,
            source.id,
          ).getSingleOrNull();
          if (existing != null) {
            continue;
          }
          final row = await _insert(
            periodKey: periodKey,
            incomeSourceId: source.id,
            pay: await _defaultPay(periodKey, source.id),
          );
          created.add(row.toDomain());
        }
        return created;
      });

  @override
  Future<List<PeriodIncome>> ensureSource(
    String incomeSourceId, {
    required String fromKey,
    required String toKey,
  }) => _db.transaction(() async {
    await _source(incomeSourceId);
    final created = <PeriodIncome>[];
    // Oldest first, so each new entry copies the one just made before it.
    for (
      var key = fromKey;
      key.compareTo(toKey) <= 0;
      key = BudgetPeriod.nextKey(key)
    ) {
      if (await _liveEntry(key, incomeSourceId).getSingleOrNull() != null) {
        continue;
      }
      final row = await _insert(
        periodKey: key,
        incomeSourceId: incomeSourceId,
        pay: await _defaultPay(key, incomeSourceId),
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
      await _ensureCovers(periodKey, incomeSourceId);
      final row = await _insert(
        periodKey: periodKey,
        incomeSourceId: incomeSourceId,
        pay: (
          amountMinor: amount.minor,
          paydays: (await _defaultPay(periodKey, incomeSourceId)).paydays,
        ),
      );
      return row.toDomain();
    });
  }

  @override
  Future<PeriodIncome> setFixedPay(
    String periodKey,
    String incomeSourceId, {
    required Money amount,
    required int timesPaid,
  }) {
    InputValidators.ensure(InputValidators.nonNegativeAmount(amount));
    final pay = (amountMinor: amount.minor, paydays: _paydaysColumn(timesPaid));
    return _db.transaction(() async {
      final existing = await _liveEntry(
        periodKey,
        incomeSourceId,
      ).getSingleOrNull();
      if (existing != null) {
        await _update(
          existing.id,
          PeriodIncomeTableCompanion(
            amountMinor: Value(pay.amountMinor),
            paydays: Value(pay.paydays),
          ),
        );
        return existing
            .copyWith(amountMinor: pay.amountMinor, paydays: Value(pay.paydays))
            .toDomain();
      }
      await _ensureCovers(periodKey, incomeSourceId);
      final row = await _insert(
        periodKey: periodKey,
        incomeSourceId: incomeSourceId,
        pay: pay,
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
      await _ensureCovers(periodKey, incomeSourceId);
      final row = await _insert(
        periodKey: periodKey,
        incomeSourceId: incomeSourceId,
        pay: await _defaultPay(periodKey, incomeSourceId),
        units: units,
      );
      return row.toDomain();
    });
  }

  @override
  Future<({List<PeriodIncome> removed, List<PeriodIncome> kept})>
  removeUnusedAfter(String periodKey) => _db.transaction(() async {
    final rows =
        await (_db.select(_table)
              ..where(
                (t) =>
                    t.deletedAt.isNull() &
                    t.periodKey.isBiggerThanValue(periodKey),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.periodKey),
                (t) => OrderingTerm.asc(t.createdAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    final removed = <PeriodIncome>[];
    final kept = <PeriodIncome>[];
    // An entry is removed only when it equals its default, so removing it
    // never changes the default of a later entry: the order does not matter.
    for (final row in rows) {
      final sourceIsLive =
          await (_db.select(_db.incomeSourcesTable)..where(
                (t) => t.id.equals(row.incomeSourceId) & t.deletedAt.isNull(),
              ))
              .getSingleOrNull() !=
          null;
      if (!sourceIsLive) {
        // A deleted source counts nowhere; its entries are left as they are.
        continue;
      }
      final untouched =
          row.units == null &&
          (amountMinor: row.amountMinor, paydays: row.paydays) ==
              await _defaultPay(row.periodKey, row.incomeSourceId);
      if (!untouched) {
        kept.add(row.toDomain());
        continue;
      }
      final now = _clock().toUtc();
      await (_db.update(_table)..where((t) => t.id.equals(row.id))).write(
        PeriodIncomeTableCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      removed.add(row.toDomain());
    }
    return (removed: removed, kept: kept);
  });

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
