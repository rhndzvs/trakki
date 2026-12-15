import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_transaction_repository.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/validators/transaction_validator.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

Matcher throwsValidation(TransactionValidationError error) => throwsA(
  isA<TransactionValidationException>().having((e) => e.error, 'error', error),
);

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalTransactionRepository repo;
  late String wantsId;
  late String savingsId;

  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
    repo = LocalTransactionRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    final categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    wantsId = (await categories.add(
      name: 'Wants',
      kind: CategoryKind.spending,
      iconKey: 'shoppingBag',
      colorKey: 'lilac',
    )).id;
    savingsId = (await categories.add(
      name: 'Savings',
      kind: CategoryKind.savings,
      iconKey: 'piggyBank',
      colorKey: 'pink',
    )).id;
  });

  tearDown(() => db.close());

  Future<Transaction> expense(
    DateTime on, {
    String? category,
    int minor = 1000,
  }) => repo.add(
    type: TransactionType.expense,
    amount: Money(minor),
    occurredOn: on,
    categoryId: category ?? wantsId,
  );

  test('adds and reads back a transaction', () async {
    final t = await repo.add(
      type: TransactionType.expense,
      amount: const Money(25050),
      occurredOn: DateTime(2026, 11, 3, 23, 30),
      categoryId: wantsId,
      note: 'Dinner',
    );

    final read = await repo.getById(t.id);
    expect(read, t);
    expect(read!.amount, const Money(25050));
    expect(read.occurredOn, d(2026, 11, 3));
    final row = await db.select(db.transactionsTable).getSingle();
    expect(row.occurredOn, '2026-11-03');
    expect(row.createdAt, clock.now);
    expect(row.createdAt.isUtc, isTrue);
  });

  group('validation', () {
    test('rejects zero and negative amounts', () async {
      expect(
        () => expense(d(2026, 11, 3), minor: 0),
        throwsValidation(TransactionValidationError.amountNotPositive),
      );
      expect(
        () => expense(d(2026, 11, 3), minor: -100),
        throwsValidation(TransactionValidationError.amountNotPositive),
      );
    });

    test('expense needs a category', () async {
      expect(
        () => repo.add(
          type: TransactionType.expense,
          amount: const Money(100),
          occurredOn: d(2026, 11, 3),
        ),
        throwsValidation(TransactionValidationError.expenseNeedsCategory),
      );
    });

    test('income must not have a category', () async {
      expect(
        () => repo.add(
          type: TransactionType.income,
          amount: const Money(100),
          occurredOn: d(2026, 11, 3),
          categoryId: wantsId,
        ),
        throwsValidation(TransactionValidationError.incomeHasCategory),
      );
    });

    test('income without a category is fine', () async {
      final t = await repo.add(
        type: TransactionType.income,
        amount: const Money(500000),
        occurredOn: d(2026, 11, 3),
      );
      expect(t.categoryId, isNull);
    });

    test('update validates too', () async {
      final t = await expense(d(2026, 11, 3));
      expect(
        () => repo.update(t.copyWith(amount: Money.zero)),
        throwsValidation(TransactionValidationError.amountNotPositive),
      );
      expect(
        () => repo.update(t.copyWith(categoryId: null)),
        throwsValidation(TransactionValidationError.expenseNeedsCategory),
      );
    });

    test('nothing is written when validation fails', () async {
      await expectLater(
        () => expense(d(2026, 11, 3), minor: 0),
        throwsA(isA<TransactionValidationException>()),
      );
      expect(await db.select(db.transactionsTable).get(), isEmpty);
    });
  });

  test('update changes updated_at but not created_at', () async {
    final t = await expense(d(2026, 11, 3));
    final created = clock.now;
    clock.advance(const Duration(hours: 2));

    await repo.update(t.copyWith(amount: const Money(2000), note: 'Edited'));

    final row = await db.select(db.transactionsTable).getSingle();
    expect(row.amountMinor, 2000);
    expect(row.note, 'Edited');
    expect(row.createdAt, created);
    expect(row.updatedAt, clock.now);
  });

  test('soft delete hides the row from reads but keeps it', () async {
    final keep = await expense(d(2026, 11, 3));
    final gone = await expense(d(2026, 11, 4));
    clock.advance();

    await repo.delete(gone.id);

    expect(await repo.getById(gone.id), isNull);
    final list = await repo.watchInRange(d(2026, 11, 1), d(2026, 11, 30)).first;
    expect(list.map((t) => t.id), [keep.id]);

    final rows = await db.select(db.transactionsTable).get();
    expect(rows, hasLength(2));
    final deleted = rows.singleWhere((r) => r.id == gone.id);
    expect(deleted.deletedAt, clock.now);
    expect(deleted.updatedAt, clock.now);
  });

  test('a deleted transaction cannot be edited or deleted again', () async {
    final t = await expense(d(2026, 11, 3));
    await repo.delete(t.id);
    expect(() => repo.update(t), throwsStateError);
    expect(() => repo.delete(t.id), throwsStateError);
  });

  group('date range', () {
    test('includes both boundary days and excludes the days outside', () async {
      await expense(d(2026, 11, 2)); // day before
      final first = await expense(d(2026, 11, 3));
      final middle = await expense(d(2026, 11, 20));
      final last = await expense(d(2026, 12, 2));
      await expense(d(2026, 12, 3)); // day after

      final list = await repo
          .watchInRange(d(2026, 11, 3), d(2026, 12, 2))
          .first;

      expect(list.map((t) => t.id), [last.id, middle.id, first.id]);
    });

    test('ignores the time of day on the range ends', () async {
      final t = await expense(d(2026, 11, 30));
      final list = await repo
          .watchInRange(
            DateTime.utc(2026, 11, 30, 18),
            DateTime.utc(2026, 11, 30, 6),
          )
          .first;
      expect(list.map((x) => x.id), [t.id]);
    });

    test('by period uses the period start and end', () async {
      await expense(d(2026, 11, 2));
      final inside = await expense(d(2026, 12, 2));
      await expense(d(2026, 12, 3));

      final period = BudgetPeriod.fromKey('2026-11', 3);
      final list = await repo.watchInPeriod(period).first;

      expect(list.map((t) => t.id), [inside.id]);
    });

    test('by category within a range', () async {
      final want = await expense(d(2026, 11, 5));
      await expense(d(2026, 11, 6), category: savingsId);
      await expense(d(2026, 12, 5)); // right category, outside range

      final list = await repo
          .watchForCategoryInRange(wantsId, d(2026, 11, 1), d(2026, 11, 30))
          .first;

      expect(list.map((t) => t.id), [want.id]);
    });
  });

  test('watch emits again after a write', () async {
    final stream = repo.watchInRange(d(2026, 11, 1), d(2026, 11, 30));
    final emissions = <int>[];
    final sub = stream.listen((list) => emissions.add(list.length));

    await pumpEventQueue();
    await expense(d(2026, 11, 5));
    await pumpEventQueue();
    await sub.cancel();

    expect(emissions, [0, 1]);
  });
}
