import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_transaction_repository.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalCategoryRepository repo;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    repo = LocalCategoryRepository(db, clock: clock.call, uuid: const Uuid());
  });

  tearDown(() => db.close());

  Future<Category> add(
    String name, {
    CategoryKind kind = CategoryKind.spending,
  }) => repo.add(name: name, kind: kind, iconKey: 'wallet', colorKey: 'pink');

  Future<CategoryRow> row(String id) => (db.select(
    db.categoriesTable,
  )..where((t) => t.id.equals(id))).getSingle();

  test('new categories go to the end of the sort order', () async {
    final a = await add('Commute');
    final b = await add('Savings');
    final c = await add('Wants');

    expect([a.sortOrder, b.sortOrder, c.sortOrder], [0, 1, 2]);
    final list = await repo.watchActive().first;
    expect(list.map((x) => x.name), ['Commute', 'Savings', 'Wants']);
  });

  test('stores the kind, and leaves the unused columns empty', () async {
    for (final (kind, text) in [
      (CategoryKind.spending, 'spending'),
      (CategoryKind.savings, 'savings'),
    ]) {
      final added = await repo.add(
        name: text,
        kind: kind,
        iconKey: 'bus',
        colorKey: 'sky',
      );
      expect((await repo.getById(added.id))!.kind, kind);
      final saved = await row(added.id);
      expect(saved.kind, text);
      expect(saved.unitRateMinor, isNull);
      expect(saved.unitLabel, isNull);
    }
  });

  test('reorder sets the order', () async {
    final a = await add('A');
    final b = await add('B');
    final c = await add('C');

    await repo.reorder([c.id, a.id, b.id]);

    final list = await repo.watchActive().first;
    expect(list.map((x) => x.name), ['C', 'A', 'B']);
    expect(list.map((x) => x.sortOrder), [0, 1, 2]);
  });

  test('rename, recolor, and change icon update updated_at', () async {
    final a = await add('Wants');
    final created = clock.now;

    clock.advance();
    await repo.rename(a.id, 'Fun money');
    expect((await row(a.id)).updatedAt, clock.now);

    clock.advance();
    await repo.recolor(a.id, 'lilac');
    clock.advance();
    await repo.changeIcon(a.id, 'gameController');

    final r = await row(a.id);
    expect(r.name, 'Fun money');
    expect(r.colorKey, 'lilac');
    expect(r.iconKey, 'gameController');
    expect(r.updatedAt, clock.now);
    expect(r.createdAt, created);
  });

  test('archive hides from active but keeps the row and its history', () async {
    final wants = await add('Wants');
    final family = await add('Family Support');
    final transactions = LocalTransactionRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    await transactions.add(
      type: TransactionType.expense,
      amount: const Money(5000),
      occurredOn: DateTime.utc(2026, 11, 5),
      categoryId: wants.id,
    );

    await repo.archive(wants.id);

    final active = await repo.watchActive().first;
    expect(active.map((c) => c.id), [family.id]);
    final all = await repo.watchAll().first;
    expect(all.map((c) => c.id), [wants.id, family.id]);
    expect(all.first.archived, isTrue);
    final history = await transactions
        .watchForCategoryInRange(
          wants.id,
          DateTime.utc(2026, 11, 1),
          DateTime.utc(2026, 11, 30),
        )
        .first;
    expect(history, hasLength(1));

    await repo.unarchive(wants.id);
    expect(await repo.watchActive().first, hasLength(2));
  });

  test('soft delete hides the category everywhere but keeps the row', () async {
    final a = await add('Old');
    final b = await add('Keep');

    await repo.delete(a.id);

    expect(await repo.getById(a.id), isNull);
    expect((await repo.watchAll().first).map((c) => c.id), [b.id]);
    expect((await row(a.id)).deletedAt, isNotNull);
    expect(() => repo.rename(a.id, 'Back'), throwsStateError);
  });

  test('a deleted category does not hold a sort position', () async {
    final a = await add('A');
    await add('B');
    await repo.delete(a.id);
    final c = await add('C');
    expect(c.sortOrder, 2);
  });
}
