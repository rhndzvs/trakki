import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart' show SqliteException;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 11, 3);

  setUp(() async {
    db = openTestDatabase();
    await db
        .into(db.categoriesTable)
        .insert(
          CategoriesTableCompanion.insert(
            id: 'cat-1',
            createdAt: now,
            updatedAt: now,
            name: 'Wants',
            kind: 'spending',
            iconKey: 'wallet',
            colorKey: 'lilac',
            sortOrder: 0,
          ),
        );
  });

  tearDown(() => db.close());

  Future<void> addAllocation(String id) => db
      .into(db.allocationsTable)
      .insert(
        AllocationsTableCompanion.insert(
          id: id,
          createdAt: now,
          updatedAt: now,
          periodKey: '2026-11',
          categoryId: 'cat-1',
          mode: 'percent',
          value: 2000,
        ),
      );

  Future<void> addBudget(String id) => db
      .into(db.periodBudgetsTable)
      .insert(
        PeriodBudgetsTableCompanion.insert(
          id: id,
          createdAt: now,
          updatedAt: now,
          periodKey: '2026-11',
        ),
      );

  group('allocations (period_key, category_id)', () {
    test('two live rows for the same pair are rejected', () async {
      await addAllocation('a1');
      expect(() => addAllocation('a2'), throwsA(isA<SqliteException>()));
    });

    test('a soft-deleted row does not block a new one', () async {
      await addAllocation('a1');
      await (db.update(db.allocationsTable)..where((t) => t.id.equals('a1')))
          .write(AllocationsTableCompanion(deletedAt: Value(now)));

      await addAllocation('a2');

      final rows = await db.select(db.allocationsTable).get();
      expect(rows, hasLength(2));
    });
  });

  group('period_budgets (period_key)', () {
    test('two live rows for the same period are rejected', () async {
      await addBudget('b1');
      expect(() => addBudget('b2'), throwsA(isA<SqliteException>()));
    });

    test('a soft-deleted row does not block a new one', () async {
      await addBudget('b1');
      await (db.update(db.periodBudgetsTable)..where((t) => t.id.equals('b1')))
          .write(PeriodBudgetsTableCompanion(deletedAt: Value(now)));

      await addBudget('b2');

      expect(await db.select(db.periodBudgetsTable).get(), hasLength(2));
    });
  });

  test('database check rejects a non-positive transaction amount', () async {
    expect(
      () => db
          .into(db.transactionsTable)
          .insert(
            TransactionsTableCompanion.insert(
              id: 't1',
              createdAt: now,
              updatedAt: now,
              type: 'income',
              amountMinor: 0,
              occurredOn: '2026-11-03',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });
}
