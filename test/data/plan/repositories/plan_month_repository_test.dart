import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/plan_store.dart';

void main() {
  late PlanStore store;
  late SeededPlan seeded;
  setUp(() async {
    store = PlanStore(); // today is Dec 15, 2026
    seeded = await store.seed(); // starts Nov 3, 2026, no end date
  });
  tearDown(() => store.close());

  test(
    'ensureMonths creates the months up to today, each with every category',
    () async {
      final months = await store.months.getAll(seeded.plan.id);
      expect(months.map((m) => m.ref), [
        const MonthRef(2026, 11),
        const MonthRef(2026, 12),
      ]);
      for (final m in months) {
        expect(m.inputs, hasLength(6));
        expect(m.monthlyIncome, 2000000);
      }
      expect(months.first.workdays, 20);
    },
  );

  test('ensureMonths backfills skipped months and is idempotent', () async {
    store.clock.time = DateTime(2027, 3, 2);
    final created = await store.months.ensureMonths(
      plan: seeded.plan,
      categories: seeded.categories,
      today: store.clock.today,
    );
    expect(created.map((m) => m.ref.key), ['2027-01', '2027-02', '2027-03']);
    final again = await store.months.ensureMonths(
      plan: seeded.plan,
      categories: seeded.categories,
      today: store.clock.today,
    );
    expect(again, isEmpty);
  });

  test('watchAll streams months oldest first with their inputs', () async {
    final months = await store.months.watchAll(seeded.plan.id).first;
    expect(months.map((m) => m.month), [11, 12]);
    expect(months.last.inputFor(seeded['Food'].id)!.pct, 3000);
  });

  test('update saves values and stamps only the rows that changed', () async {
    final dec = seeded.month(2026, 12);
    final food = dec.inputFor(seeded['Food'].id)!;
    final rent = dec.inputFor(seeded['Rent & Bills'].id)!;
    store.tick(10);
    await store.months.update(
      dec.copyWith(
        monthlyIncome: () => 2500000,
        inputs: [
          for (final i in dec.inputs)
            i.id == food.id ? i.copyWith(pct: () => 3500) : i,
        ],
      ),
    );
    final stored = (await store.months.getAll(seeded.plan.id)).last;
    expect(stored.monthlyIncome, 2500000);
    expect(stored.updatedAt, store.clock.nowMillis);
    final storedFood = stored.inputFor(food.categoryId)!;
    expect(storedFood.pct, 3500);
    expect(storedFood.updatedAt, store.clock.nowMillis);
    expect(storedFood.createdAt, food.createdAt);
    expect(stored.inputFor(rent.categoryId)!.updatedAt, rent.updatedAt);
  });

  test('update refuses invalid values', () async {
    final dec = seeded.month(2026, 12);
    expect(
      () => store.months.update(dec.copyWith(workdays: 32)),
      throwsArgumentError,
    );
    expect(
      () => store.months.update(dec.copyWith(monthlyIncome: () => -1)),
      throwsArgumentError,
    );
  });

  test('deleted months and inputs never come back', () async {
    final dec = seeded.month(2026, 12);
    final foodInput = dec.inputFor(seeded['Food'].id)!;
    await (store.db.update(store.db.monthCategoriesTable)
          ..where((i) => i.id.equals(foodInput.id)))
        .write(const MonthCategoriesTableCompanion(deletedAt: Value(1)));
    var months = await store.months.getAll(seeded.plan.id);
    expect(months.last.inputFor(seeded['Food'].id), isNull);
    expect(months.last.inputs, hasLength(5));

    await (store.db.update(store.db.planMonthsTable)
          ..where((m) => m.id.equals(dec.id)))
        .write(const PlanMonthsTableCompanion(deletedAt: Value(1)));
    months = await store.months.watchAll(seeded.plan.id).first;
    expect(months.map((m) => m.month), [11]);
  });

  test(
    'a deleted month and its inputs are revived with their old ids',
    () async {
      final dec = seeded.month(2026, 12);
      await (store.db.update(store.db.monthCategoriesTable)
            ..where((i) => i.monthId.equals(dec.id)))
          .write(const MonthCategoriesTableCompanion(deletedAt: Value(1)));
      await (store.db.update(store.db.planMonthsTable)
            ..where((m) => m.id.equals(dec.id)))
          .write(const PlanMonthsTableCompanion(deletedAt: Value(1)));

      final revived = await store.months.ensureMonths(
        plan: seeded.plan,
        categories: seeded.categories,
        today: store.clock.today,
      );
      expect(revived.single.id, dec.id);
      expect(
        revived.single.inputs.map((i) => i.id).toSet(),
        dec.inputs.map((i) => i.id).toSet(),
      );
      final rows = await store.db.select(store.db.planMonthsTable).get();
      expect(rows, hasLength(2));
      final stored = (await store.months.getAll(seeded.plan.id)).last;
      expect(stored.id, dec.id);
      expect(stored.inputs, hasLength(6));
      expect(
        await store.db.select(store.db.monthCategoriesTable).get(),
        hasLength(12),
      );
    },
  );
}
