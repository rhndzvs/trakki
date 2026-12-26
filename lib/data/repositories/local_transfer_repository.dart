import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/transfer.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalTransferRepository implements TransferRepository {
  LocalTransferRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $TransfersTableTable get _table => _db.transfersTable;

  @override
  Stream<List<Transfer>> watchAll() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.occurredOn),
              (t) => OrderingTerm.desc(t.createdAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<Transfer?> getById(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<Transfer> add({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required DateTime occurredOn,
  }) async {
    final now = _clock().toUtc();
    final row = await _db
        .into(_table)
        .insertReturning(
          TransfersTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            fromAccountId: fromAccountId,
            toAccountId: toAccountId,
            amountMinor: amount.minor,
            occurredOn: DateOnly.toIso(occurredOn),
          ),
        );
    return row.toDomain();
  }

  @override
  Future<void> update(Transfer transfer) => _write(
    transfer.id,
    TransfersTableCompanion(
      fromAccountId: Value(transfer.fromAccountId),
      toAccountId: Value(transfer.toAccountId),
      amountMinor: Value(transfer.amount.minor),
      occurredOn: Value(DateOnly.toIso(transfer.occurredOn)),
    ),
  );

  @override
  Future<void> delete(String id) =>
      _write(id, TransfersTableCompanion(deletedAt: Value(_clock().toUtc())));

  /// Updates one live row and stamps `updated_at`.
  Future<void> _write(String id, TransfersTableCompanion changes) async {
    final count =
        await (_db.update(_table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_clock().toUtc())));
    if (count == 0) {
      throw StateError('No transfer with id $id');
    }
  }
}
