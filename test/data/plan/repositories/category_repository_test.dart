import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/plan_store.dart';

const fun = CategoryDraft(
  name: ' Fun ',
  kind: CategoryKind.percent,
  colorKey: 'brown',
  iconKey: 'games',
  defaultPct: 500,
);

void main() {
  late PlanStore store;
  late SeededPlan seeded;
  setUp(() async {
    store = PlanStore(); // today is Dec 15, 2026
    seeded = await store.seed();
  });
  tearDown(() => store.close());

  Future<PlanMonth> month(int m) async =>
      (await store.months.getAll(seeded.plan.id))
          .firstWhere((x) => x.month == m);

  group('add', () {
    test(
      'goes last, trimmed, and joins the current month on, not past ones',
      () async {
        final added = await store.categories.add(seeded.plan.id, fun);
        expect(added.name, 'Fun');
        expect(added.position, 6);
        expect(added.createdAt, store.clock.nowMillis);
        expect((await month(11)).inputFor(added.id), isNull);
        expect((await month(12)).inputFor(added.id)!.pct, 500);
        final all = await store.categories.watchAll(seeded.plan.id).first;
        expect(all.last.id, added.id);
      },
    );

    test(
      'refuses an incomplete draft, a duplicate name or color, or a 9th',
      () async {
        expect(
          () => store.categories.add(
            seeded.plan.id,
            fun.copyWith(defaultPct: () => null),
          ),
          throwsArgumentError,
        );
        expect(
          () =>
              store.categories.add(seeded.plan.id, fun.copyWith(name: 'food')),
          throwsArgumentError,
        );
        expect(
          () => store.categories.add(
            seeded.plan.id,
            fun.copyWith(colorKey: 'lime'),
          ),
          throwsArgumentError,
        );
        await store.categories.add(seeded.plan.id, fun);
        await store.categories.add(
          seeded.plan.id,
          fun.copyWith(name: 'Pets', colorKey: 'teal'),
        );
        expect(
          () => store.categories.add(
            seeded.plan.id,
            fun.copyWith(name: 'Ninth', colorKey: 'violet2'),
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('update', () {
    test('renames and recolors, stamping updatedAt', () async {
      store.tick();
      final food = seeded['Food'];
      await store.categories.update(
        food.copyWith(name: ' Groceries ', colorKey: 'teal'),
      );
      final stored = (await store.categories.getAll(seeded.plan.id))
          .firstWhere((c) => c.id == food.id);
      expect(stored.name, 'Groceries');
      expect(stored.colorKey, 'teal');
      expect(stored.updatedAt, store.clock.nowMillis);
      expect(stored.createdAt, food.createdAt);
    });

    test('the kind can never change', () async {
      final food = seeded['Food'];
      expect(
        () => store.categories.update(
          food.copyWith(rule: const FixedAmountRule(defaultAmount: 5)),
        ),
        throwsArgumentError,
      );
    });

    test('a name or color taken by another category is refused', () async {
      expect(
        () => store.categories.update(seeded['Food'].copyWith(name: 'WANTS')),
        throwsArgumentError,
      );
    });
  });

  group('remove', () {
    test('Savings is never removed', () async {
      final r = await store.categories.remove(seeded['Savings'].id);
      expect(r, isA<CannotRemoveSavings>());
      expect(await store.categories.getAll(seeded.plan.id), hasLength(6));
    });

    test(
      'without entries: deleted everywhere, and it never comes back',
      () async {
        final food = seeded['Food'];
        expect(await store.categories.remove(food.id), isA<DeleteCategory>());
        final all = await store.categories.watchAll(seeded.plan.id).first;
        expect(all.map((c) => c.id), isNot(contains(food.id)));
        expect((await month(11)).inputFor(food.id), isNull);
        expect((await month(12)).inputFor(food.id), isNull);
        expect(() => store.categories.update(food), throwsStateError);
      },
    );

    test(
      'with entries only in past months: archived from this month',
      () async {
        final food = seeded['Food'];
        await store.entries.add(
          monthId: (await month(11)).id,
          categoryId: food.id,
          date: DateTime(2026, 11, 20),
          note: 'Lunch',
          amount: 15000,
        );
        expect(
          await store.categories.remove(food.id),
          const ArchiveCategory(MonthRef(2026, 12)),
        );
        expect((await month(11)).inputFor(food.id), isNotNull);
        expect((await month(12)).inputFor(food.id), isNull);
        final stored = (await store.categories.getAll(seeded.plan.id))
            .firstWhere((c) => c.id == food.id);
        expect(stored.archivedFrom, const MonthRef(2026, 12));
      },
    );

    test('with entries this month: archived from next month', () async {
      final food = seeded['Food'];
      await store.entries.add(
        monthId: (await month(12)).id,
        categoryId: food.id,
        date: DateTime(2026, 12, 3),
        note: 'Lunch',
        amount: 15000,
      );
      expect(
        await store.categories.remove(food.id),
        const ArchiveCategory(MonthRef(2027, 1)),
      );
      expect((await month(12)).inputFor(food.id), isNotNull);
    });

    test('a plan keeps at least 2 categories', () async {
      final custom = PlanStore();
      final two = await custom.seed(preset: PlanPreset.custom);
      await expectLater(
        custom.categories.remove(two['Spending'].id),
        throwsStateError,
      );
      await custom.close();
    });
  });
}
