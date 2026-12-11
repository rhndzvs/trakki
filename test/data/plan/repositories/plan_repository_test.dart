import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/plan_store.dart';

void main() {
  late PlanStore store;
  setUp(() => store = PlanStore());
  tearDown(() => store.close());

  test('nothing before setup', () async {
    expect(await store.plans.getActive(), isNull);
    expect(await store.plans.watchActive().first, isNull);
  });

  test(
    'create saves the plan and its categories with ids and stamps',
    () async {
      final seeded = await store.seed();
      final plan = (await store.plans.getActive())!;
      expect(plan.id, seeded.plan.id);
      expect(plan.name, 'Salary');
      expect(plan.startDate, DateTime.utc(2026, 11, 3));
      expect(plan.defaultMonthlyIncome, 2000000);
      expect(plan.createdAt, plan.updatedAt);
      final categories = await store.categories.getAll(plan.id);
      expect(categories.map((c) => c.name), [
        'Rent & Bills',
        'Commute',
        'Food',
        'Family',
        'Wants',
        'Savings',
      ]);
      expect(
        categories[1].rule,
        const PerDayRule(ratePerDay: 10000, monthlyCap: 200000),
      );
    },
  );

  test('only one live plan', () async {
    await store.seed();
    expect(() => store.seed(), throwsStateError);
  });

  test('an invalid draft is refused and nothing is saved', () async {
    final student = presetDraft(PlanPreset.student, DateTime(2026, 11, 3));
    expect(() => store.plans.create(student), throwsArgumentError);
    expect(await store.plans.getActive(), isNull);
  });

  test('update stamps updatedAt from the clock and keeps createdAt', () async {
    final seeded = await store.seed();
    store.tick(5);
    final saved = await store.plans.update(
      seeded.plan.copyWith(
        name: 'New name',
        endDate: () => DateTime(2027, 6, 30),
      ),
    );
    final stored = (await store.plans.getActive())!;
    expect(stored.name, 'New name');
    expect(stored.endDate, DateTime.utc(2027, 6, 30));
    expect(stored.updatedAt, store.clock.nowMillis);
    expect(stored.createdAt, seeded.plan.createdAt);
    expect(saved.updatedAt, stored.updatedAt);
  });

  test('update refuses an invalid plan', () async {
    final seeded = await store.seed();
    expect(
      () => store.plans.update(seeded.plan.copyWith(name: ' ')),
      throwsArgumentError,
    );
    expect(
      () => store.plans.update(
        seeded.plan.copyWith(endDate: () => DateTime(2026, 1, 1)),
      ),
      throwsArgumentError,
    );
  });

  test('a deleted plan never comes back', () async {
    final seeded = await store.seed();
    await (store.db.update(store.db.plansTable)
          ..where((p) => p.id.equals(seeded.plan.id)))
        .write(const PlansTableCompanion(deletedAt: Value(1)));
    expect(await store.plans.getActive(), isNull);
    expect(await store.plans.watchActive().first, isNull);
    expect(() => store.plans.update(seeded.plan), throwsStateError);
  });
}
