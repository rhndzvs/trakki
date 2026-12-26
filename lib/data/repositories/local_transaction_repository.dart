import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/money/money.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../../domain/models/budget_period.dart';
// Prefixed because Drift has its own `Transaction` class.
import '../../domain/models/transaction.dart' as domain;
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/validators/transaction_validator.dart';
import '../database/app_database.dart';
import 'row_mappers.dart';

class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository(
    this._db, {
    required this._clock,
    required this._uuid,
  });

  final AppDatabase _db;
  final Clock _clock;
  final Uuid _uuid;

  $TransactionsTableTable get _table => _db.transactionsTable;

  // `YYYY-MM-DD` sorts as text in date order, so BETWEEN works on strings.
  Stream<List<domain.Transaction>> _watch(
    DateTime from,
    DateTime to, {
    String? categoryId,
  }) {
    final query = _db.select(_table)
      ..where(
        (t) =>
            t.deletedAt.isNull() &
            t.occurredOn.isBetweenValues(
              DateOnly.toIso(from),
              DateOnly.toIso(to),
            ),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredOn),
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    return query.watch().map((rows) => rows.map((r) => r.toDomain()).toList());
  }

  @override
  Stream<List<domain.Transaction>> watchInRange(DateTime from, DateTime to) =>
      _watch(from, to);

  @override
  Stream<List<domain.Transaction>> watchInPeriod(BudgetPeriod period) =>
      _watch(period.start, period.end);

  @override
  Stream<List<domain.Transaction>> watchForCategoryInRange(
    String categoryId,
    DateTime from,
    DateTime to,
  ) => _watch(from, to, categoryId: categoryId);

  @override
  Stream<DateTime?> watchEarliestDate() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.occurredOn)])
            ..limit(1))
          .watchSingleOrNull()
          .map((row) => row?.toDomain().occurredOn);

  @override
  Stream<List<domain.Transaction>> watchWithAccount() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull() & t.accountId.isNotNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.createdAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Stream<List<domain.Transaction>> watchPay() =>
      (_db.select(_table)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.incomeSourceId.isNotNull() &
                  t.type.equals(
                    transactionTypeToDb[domain.TransactionType.income]!,
                  ),
            )
            ..orderBy([
              (t) => OrderingTerm.desc(t.occurredOn),
              (t) => OrderingTerm.desc(t.createdAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<domain.Transaction?> getById(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<domain.Transaction> add({
    required domain.TransactionType type,
    required Money amount,
    required DateTime occurredOn,
    String? categoryId,
    String? incomeSourceId,
    DateTime? payday,
    String? accountId,
    String? note,
  }) async {
    TransactionValidator.ensureValid(
      type: type,
      amount: amount,
      categoryId: categoryId,
    );
    final now = _clock().toUtc();
    final row = await _db
        .into(_table)
        .insertReturning(
          TransactionsTableCompanion.insert(
            id: _uuid.v4(),
            createdAt: now,
            updatedAt: now,
            type: transactionTypeToDb[type]!,
            amountMinor: amount.minor,
            occurredOn: DateOnly.toIso(occurredOn),
            categoryId: Value(categoryId),
            incomeSourceId: Value(incomeSourceId),
            payday: Value(payday == null ? null : DateOnly.toIso(payday)),
            accountId: Value(accountId),
            note: Value(note),
          ),
        );
    return row.toDomain();
  }

  @override
  Future<void> update(domain.Transaction transaction) async {
    TransactionValidator.ensureValid(
      type: transaction.type,
      amount: transaction.amount,
      categoryId: transaction.categoryId,
    );
    await _write(
      transaction.id,
      TransactionsTableCompanion(
        type: Value(transactionTypeToDb[transaction.type]!),
        amountMinor: Value(transaction.amount.minor),
        occurredOn: Value(DateOnly.toIso(transaction.occurredOn)),
        categoryId: Value(transaction.categoryId),
        incomeSourceId: Value(transaction.incomeSourceId),
        payday: Value(switch (transaction.payday) {
          final day? => DateOnly.toIso(day),
          null => null,
        }),
        accountId: Value(transaction.accountId),
        note: Value(transaction.note),
      ),
    );
  }

  @override
  Future<void> delete(String id) => _write(
    id,
    TransactionsTableCompanion(deletedAt: Value(_clock().toUtc())),
  );

  /// Updates one live row and stamps `updated_at`.
  Future<void> _write(String id, TransactionsTableCompanion changes) async {
    final count =
        await (_db.update(_table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(changes.copyWith(updatedAt: Value(_clock().toUtc())));
    if (count == 0) {
      throw StateError('No transaction with id $id');
    }
  }
}
