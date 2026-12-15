import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_period_budget_repository.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalPeriodBudgetRepository repo;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    repo = LocalPeriodBudgetRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
  });

  tearDown(() => db.close());

  Future<List<PeriodBudgetRow>> allRows() =>
      db.select(db.periodBudgetsTable).get();

  test('getOrCreate creates with add-unallocated-to-savings on', () async {
    final budget = await repo.getOrCreate('2026-11');

    expect(budget.periodKey, '2026-11');
    expect(budget.addUnallocatedToSavings, isTrue);
  });

  test('getOrCreate returns the same row every time', () async {
    final a = await repo.getOrCreate('2026-11');
    await Future.wait([
      repo.getOrCreate('2026-11'),
      repo.watch('2026-11').first,
    ]);
    final b = await repo.getOrCreate('2026-11');

    expect(b.id, a.id);
    expect(await allRows(), hasLength(1));
  });

  test('each period has its own budget', () async {
    final nov = await repo.getOrCreate('2026-11');
    final dec = await repo.getOrCreate('2026-12');
    await repo.setAddUnallocatedToSavings('2026-11', false);

    expect(nov.id, isNot(dec.id));
    expect((await repo.getOrCreate('2026-12')).addUnallocatedToSavings, isTrue);
  });

  test('toggle updates the same row and stamps updated_at', () async {
    final before = await repo.getOrCreate('2026-11');
    clock.advance();

    await repo.setAddUnallocatedToSavings('2026-11', false);

    final after = await repo.getOrCreate('2026-11');
    expect(after.id, before.id);
    expect(after.addUnallocatedToSavings, isFalse);
    expect((await allRows()).single.updatedAt, clock.now);
  });

  test('toggle on a period with no budget creates it', () async {
    await repo.setAddUnallocatedToSavings('2027-01', false);
    expect(
      (await repo.getOrCreate('2027-01')).addUnallocatedToSavings,
      isFalse,
    );
    expect(await allRows(), hasLength(1));
  });

  test('watch emits after a toggle', () async {
    final values = <bool>[];
    final sub = repo
        .watch('2026-11')
        .listen((b) => values.add(b.addUnallocatedToSavings));
    await pumpEventQueue();

    await repo.setAddUnallocatedToSavings('2026-11', false);
    await pumpEventQueue();
    await sub.cancel();

    expect(values, [true, false]);
  });

  test('a soft-deleted budget is ignored and a new one is created', () async {
    final old = await repo.getOrCreate('2026-11');
    await repo.setAddUnallocatedToSavings('2026-11', false);
    await (db.update(db.periodBudgetsTable)..where((t) => t.id.equals(old.id)))
        .write(PeriodBudgetsTableCompanion(deletedAt: Value(clock.now)));

    final fresh = await repo.getOrCreate('2026-11');

    expect(fresh.id, isNot(old.id));
    expect(fresh.addUnallocatedToSavings, isTrue);
    expect(await allRows(), hasLength(2));
  });
}
