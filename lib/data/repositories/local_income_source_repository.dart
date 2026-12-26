import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/income_source.dart';
import '../../domain/models/paydays.dart';
import '../../domain/repositories/income_source_repository.dart';
import '../../domain/validators/input_validators.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalIncomeSourceRepository implements IncomeSourceRepository {
  LocalIncomeSourceRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $IncomeSourcesTableTable get _table => _db.incomeSourcesTable;

  @override
  Stream<List<IncomeSource>> watchActive() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull() & t.archived.equals(false))
            // Oldest first; id breaks ties so the order is total.
            ..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Stream<List<IncomeSource>> watchAll() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            // Oldest first; id breaks ties so the order is total.
            ..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<IncomeSource?> getById(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<IncomeSource> add({
    required String name,
    required PayModel payModel,
    required Money amount,
    required String startsInPeriod,
    Paydays paydays = Paydays.none,
    String? accountId,
    DateTime? paydaysFrom,
  }) async {
    InputValidators.ensure(InputValidators.name(name));
    InputValidators.ensure(InputValidators.nonNegativeAmount(amount));
    // Throws a FormatException for anything that is not YYYY-MM.
    BudgetPeriod.monthsBetween(startsInPeriod, startsInPeriod);
    final now = _clock().toUtc();
    final row = await _db
        .into(_table)
        .insertReturning(
          IncomeSourcesTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            name: name.trim(),
            payModel: payModelToDb[payModel]!,
            amountMinor: amount.minor,
            startsInPeriod: startsInPeriod,
            paydayFirst: Value(paydays.first),
            paydaySecond: Value(paydays.second),
            accountId: Value(accountId),
            paydaysFrom: Value(
              paydaysFrom == null ? null : DateOnly.toIso(paydaysFrom),
            ),
          ),
        );
    return row.toDomain();
  }

  @override
  Future<void> rename(String id, String name) {
    InputValidators.ensure(InputValidators.name(name));
    return _write(id, IncomeSourcesTableCompanion(name: Value(name.trim())));
  }

  @override
  Future<void> setPaydays(
    String id, {
    required Paydays paydays,
    required String? accountId,
    required DateTime? paydaysFrom,
  }) => _write(
    id,
    IncomeSourcesTableCompanion(
      paydayFirst: Value(paydays.first),
      paydaySecond: Value(paydays.second),
      accountId: Value(accountId),
      paydaysFrom: Value(
        paydaysFrom == null ? null : DateOnly.toIso(paydaysFrom),
      ),
    ),
  );

  @override
  Future<void> changeAmount(String id, Money amount) {
    InputValidators.ensure(InputValidators.nonNegativeAmount(amount));
    return _write(
      id,
      IncomeSourcesTableCompanion(amountMinor: Value(amount.minor)),
    );
  }

  @override
  Future<void> archive(String id, {required String endsInPeriod}) => _write(
    id,
    IncomeSourcesTableCompanion(
      archived: const Value(true),
      endsInPeriod: Value(endsInPeriod),
    ),
  );

  @override
  Future<void> unarchive(String id, {required String startsInPeriod}) => _write(
    id,
    IncomeSourcesTableCompanion(
      archived: const Value(false),
      startsInPeriod: Value(startsInPeriod),
      endsInPeriod: const Value(null),
    ),
  );

  @override
  Future<int> clampToPeriod(String periodKey) => _db.transaction(() async {
    // Keys are YYYY-MM, so comparing the text compares the months.
    final rows =
        await (_db.select(_table)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  (t.startsInPeriod.isBiggerThanValue(periodKey) |
                      t.endsInPeriod.isBiggerThanValue(periodKey)),
            ))
            .get();
    for (final row in rows) {
      final endsLater =
          row.endsInPeriod != null &&
          row.endsInPeriod!.compareTo(periodKey) > 0;
      await _write(
        row.id,
        IncomeSourcesTableCompanion(
          startsInPeriod: row.startsInPeriod.compareTo(periodKey) > 0
              ? Value(periodKey)
              : const Value.absent(),
          endsInPeriod: endsLater ? Value(periodKey) : const Value.absent(),
        ),
      );
    }
    return rows.length;
  });

  @override
  Future<void> delete(String id) => _write(
    id,
    IncomeSourcesTableCompanion(deletedAt: Value(_clock().toUtc())),
  );

  /// Updates one live row and stamps `updated_at`.
  Future<void> _write(String id, IncomeSourcesTableCompanion changes) async {
    final count =
        await (_db.update(_table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_clock().toUtc())));
    if (count == 0) {
      throw StateError('No income source with id $id');
    }
  }
}
