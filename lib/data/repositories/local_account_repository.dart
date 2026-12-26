import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalAccountRepository implements AccountRepository {
  LocalAccountRepository(this._db, {required this._clock, required this._uuid});

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $AccountsTableTable get _table => _db.accountsTable;

  @override
  Stream<List<Account>> watchAll() =>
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
  Stream<List<AccountCorrection>> watchCorrections() =>
      (_db.select(_db.accountCorrectionsTable)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.occurredOn),
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<Account?> getById(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<Account> add({
    required String name,
    required String iconKey,
    required Money openingAmount,
    DateTime? createdAt,
  }) async {
    final now = (createdAt ?? _clock()).toUtc();
    final row = await _db
        .into(_table)
        .insertReturning(
          AccountsTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            name: name,
            iconKey: iconKey,
            openingAmountMinor: openingAmount.minor,
          ),
        );
    return row.toDomain();
  }

  @override
  Future<void> edit(
    String id, {
    required String name,
    required String iconKey,
  }) => _write(
    id,
    AccountsTableCompanion(name: Value(name), iconKey: Value(iconKey)),
  );

  @override
  Future<void> setArchived(String id, {required bool archived}) =>
      _write(id, AccountsTableCompanion(archived: Value(archived)));

  @override
  Future<void> addCorrection(
    String accountId, {
    required Money amount,
    required DateTime occurredOn,
  }) async {
    final now = _clock().toUtc();
    await _db
        .into(_db.accountCorrectionsTable)
        .insert(
          AccountCorrectionsTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            accountId: accountId,
            amountMinor: amount.minor,
            occurredOn: DateOnly.toIso(occurredOn),
          ),
        );
  }

  /// Updates one live row and stamps `updated_at`.
  Future<void> _write(String id, AccountsTableCompanion changes) async {
    final count =
        await (_db.update(_table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_clock().toUtc())));
    if (count == 0) {
      throw StateError('No account with id $id');
    }
  }
}
