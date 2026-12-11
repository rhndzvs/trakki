import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/plan_store.dart';

void main() {
  late PlanStore store;
  late SeededPlan seeded;
  setUp(() async {
    store = PlanStore();
    seeded = await store.seed();
  });
  tearDown(() => store.close());

  Future<PlanEntry> add(
    String category, {
    int day = 5,
    int amount = 12000,
    int month = 12,
  }) => store.entries.add(
    monthId: seeded.month(2026, month).id,
    categoryId: seeded[category].id,
    date: DateTime(2026, month, day),
    note: 'Lunch',
    amount: amount,
  );

  test('adds entries with ids and stamps, newest first', () async {
    final first = await add('Food', day: 3);
    final second = await add('Wants', day: 9);
    expect(first.createdAt, store.clock.nowMillis);
    final all = await store.entries.watchAll().first;
    expect(all.map((e) => e.id), [second.id, first.id]);
    expect(all.last.amount, 12000);
    expect(all.last.date, DateTime.utc(2026, 12, 3));
  });

  test('refuses invalid entries', () async {
    expect(() => add('Commute'), throwsArgumentError); // per-day: computed
    expect(() => add('Food', amount: 0), throwsArgumentError);
    expect(
      () => store.entries.add(
        monthId: seeded.month(2026, 12).id,
        categoryId: seeded['Food'].id,
        date: DateTime(2026, 11, 30),
        note: '',
        amount: 100,
      ),
      throwsArgumentError,
    );
    expect(await store.entries.watchAll().first, isEmpty);
  });

  test('refuses a category that is not part of the month', () async {
    final pets = await store.categories.add(
      seeded.plan.id,
      const CategoryDraft(
        name: 'Pets',
        kind: CategoryKind.percent,
        colorKey: 'teal',
        iconKey: 'pets',
        defaultPct: 100,
      ),
    );
    expect(
      () => store.entries.add(
        monthId: seeded.month(2026, 11).id,
        categoryId: pets.id,
        date: DateTime(2026, 11, 5),
        note: '',
        amount: 100,
      ),
      throwsArgumentError,
    );
  });

  test(
    'delete hides the entry; undo brings it back with the same id',
    () async {
      final entry = await add('Food');
      store.tick();
      await store.entries.delete(entry.id);
      expect(await store.entries.watchAll().first, isEmpty);

      store.tick();
      await store.entries.restore(entry.id);
      final back = (await store.entries.watchAll().first).single;
      expect(back.id, entry.id);
      expect(back.deletedAt, isNull);
      expect(back.updatedAt, store.clock.nowMillis);
      expect(back.createdAt, entry.createdAt);
    },
  );

  test('deleted entries never come back in any read', () async {
    final kept = await add('Food');
    final gone = await add('Wants');
    await store.entries.delete(gone.id);
    final stream = await store.entries.watchAll().first;
    expect(stream.map((e) => e.id), [kept.id]);
    final snapshot = (await store.backup.read())!;
    expect(snapshot.entries.map((e) => e.id), [kept.id]);
  });

  test('deleting an unknown entry fails', () async {
    expect(() => store.entries.delete('nope'), throwsStateError);
  });
}
