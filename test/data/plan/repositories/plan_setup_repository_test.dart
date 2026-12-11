import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/plan/repositories/plan_setup_repository.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../../helpers/plan_fixtures.dart';
import '../../../helpers/plan_store.dart';

void main() {
  late PlanStore store;
  late DriftPlanSetupRepository setup;
  // Today is after the start date: Nov 3, 2026 is already in the past.
  final today = DateTime(2026, 12, 11);

  setUp(() {
    store = PlanStore(now: DateTime(2026, 12, 11, 9));
    setup = DriftPlanSetupRepository(
      store.db,
      ids: store.ids,
      clock: store.clock,
    );
  });
  tearDown(() => store.close());

  test('create saves a plan with a past start and all its months', () async {
    final plan = await setup.create(internDraft(), today: today);
    final months = await store.months.getAll(plan.id);
    // Nov 2026 to May 2027: past, current and future months.
    expect(months.map((m) => m.ref.key), [
      '2026-11',
      '2026-12',
      '2027-01',
      '2027-02',
      '2027-03',
      '2027-04',
      '2027-05',
    ]);
    final nov = months.first;
    expect(nov.workdays, 20);
    expect(nov.dailyRate, 50000);
    expect(nov.inputs, hasLength(4));
  });

  test('an entry can be logged in a past month', () async {
    final plan = await setup.create(internDraft(), today: today);
    final nov = (await store.months.getAll(plan.id)).first;
    final wants = (await store.categories.getAll(plan.id))
        .firstWhere((c) => c.name == 'Wants');
    final entry = await store.entries.add(
      monthId: nov.id,
      categoryId: wants.id,
      date: DateTime.utc(2026, 11, 20),
      note: 'Snacks',
      amount: 15000,
    );
    expect((await store.entries.watchAll().first).single.id, entry.id);
  });

  test(
    'save updates defaults and rules, keeps month values, adds months',
    () async {
      final plan = await setup.create(internDraft(), today: today);
      final categories = await store.categories.getAll(plan.id);
      final nov = (await store.months.getAll(plan.id)).first;
      await store.months.update(nov.copyWith(dailyRate: () => 60000));
      store.tick();

      final commute = categories.first;
      final savings = categories[1];
      await setup.save(
        plan: plan.copyWith(
          endDate: () => DateTime.utc(2027, 6, 30),
          defaultDailyRate: () => 70000,
        ),
        categories: [
          commute.copyWith(
            rule: const PerDayRule(ratePerDay: 25000, monthlyCap: 200000),
          ),
          savings.copyWith(rule: const SavingsRule(defaultPct: 4000)),
          ...categories.skip(2),
        ],
        today: today,
      );

      final stored = await store.categories.getAll(plan.id);
      expect(
        stored.first.rule,
        const PerDayRule(ratePerDay: 25000, monthlyCap: 200000),
      );
      expect(stored[1].rule, const SavingsRule(defaultPct: 4000));
      final months = await store.months.getAll(plan.id);
      expect(months, hasLength(8));
      // An existing month keeps its own values; the new one gets the defaults.
      expect(months.first.dailyRate, 60000);
      expect(months.first.inputFor(savings.id)!.pct, 3000);
      expect(months.last.ref, const MonthRef(2027, 6));
      expect(months.last.dailyRate, 70000);
      expect(months.last.inputFor(savings.id)!.pct, 4000);
    },
  );

  test('save changes nothing when any part is invalid', () async {
    final plan = await setup.create(internDraft(), today: today);
    final categories = await store.categories.getAll(plan.id);
    await expectLater(
      setup.save(
        plan: plan.copyWith(defaultDailyRate: () => 70000),
        categories: [
          categories.first.copyWith(name: ' '),
          ...categories.skip(1),
        ],
        today: today,
      ),
      throwsArgumentError,
    );
    expect((await store.plans.getActive())!.defaultDailyRate, 50000);
  });
}
