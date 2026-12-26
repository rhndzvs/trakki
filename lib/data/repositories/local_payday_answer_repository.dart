import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/paydays.dart';
import '../../domain/repositories/payday_answer_repository.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalPaydayAnswerRepository implements PaydayAnswerRepository {
  LocalPaydayAnswerRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $PaydayAnswersTableTable get _table => _db.paydayAnswersTable;

  @override
  Stream<List<PaydayAnswer>> watchAll() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.payday),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<void> hide(
    String incomeSourceId,
    DateTime payday, {
    required DateTime on,
  }) => _write(
    incomeSourceId,
    payday,
    PaydayAnswersTableCompanion(hiddenOn: Value(DateOnly.toIso(on))),
  );

  @override
  Future<void> skip(String incomeSourceId, DateTime payday) => _write(
    incomeSourceId,
    payday,
    const PaydayAnswersTableCompanion(skipped: Value(true)),
  );

  @override
  Future<void> clear(String incomeSourceId, DateTime payday) =>
      _update(incomeSourceId, payday, (now) {
        return PaydayAnswersTableCompanion(deletedAt: Value(now));
      });

  Future<int> _update(
    String incomeSourceId,
    DateTime payday,
    PaydayAnswersTableCompanion Function(DateTime now) changes,
  ) {
    final now = _clock().toUtc();
    return (_db.update(_table)..where(
          (t) =>
              t.deletedAt.isNull() &
              t.incomeSourceId.equals(incomeSourceId) &
              t.payday.equals(DateOnly.toIso(payday)),
        ))
        .write(changes(now).copyWith(updatedAt: Value(now)));
  }

  /// Changes the payday's answer, or adds it.
  Future<void> _write(
    String incomeSourceId,
    DateTime payday,
    PaydayAnswersTableCompanion changes,
  ) => _db.transaction(() async {
    if (await _update(incomeSourceId, payday, (_) => changes) > 0) {
      return;
    }
    final now = _clock().toUtc();
    await _db
        .into(_table)
        .insert(
          changes.copyWith(
            id: Value(_uuid.v4()),
            createdAt: Value(now),
            updatedAt: Value(now),
            incomeSourceId: Value(incomeSourceId),
            payday: Value(DateOnly.toIso(payday)),
          ),
        );
  });
}
