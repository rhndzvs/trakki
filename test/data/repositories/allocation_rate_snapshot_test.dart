import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/validators/input_validators.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

/// Each period keeps its own commute rate (ARCHITECTURE.md 7), so changing
/// the category's default rate never rewrites a past period's cost.
void main() {
  late AppDatabase db;
  late LocalAllocationRepository repo;
  late LocalCategoryRepository categories;
  late String commuteId;
  late String wantsId;

  setUp(() async {
    db = openTestDatabase();
    final clock = FakeClock();
    repo = LocalAllocationRepository(db, clock: clock.call, uuid: const Uuid());
    categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    commuteId = (await categories.add(
      name: 'Commute',
      kind: CategoryKind.rateQuantity,
      iconKey: 'bus',
      colorKey: 'sky',
      unitRate: const Money(22000),
      unitLabel: 'onsite day',
    )).id;
    wantsId = (await categories.add(
      name: 'Wants',
      kind: CategoryKind.spending,
      iconKey: 'shoppingBag',
      colorKey: 'lilac',
    )).id;
  });

  tearDown(() => db.close());

  Future<Allocation?> allocation(String key, String categoryId) async =>
      (await repo.watchForPeriod(key).first)
          .where((a) => a.categoryId == categoryId)
          .firstOrNull;

  Future<void> commutePlan(String key, {Money? rate}) => repo.set(
    periodKey: key,
    categoryId: commuteId,
    mode: AllocationMode.fixed,
    value: 176000,
    unitRate: rate,
  );

  /// What the Budget tile shows as the actual commute cost.
  Future<Money> actualCommute(String key) async =>
      CategoryStatusCalculator.actual(
        category: (await categories.getById(commuteId))!,
        period: BudgetPeriod.fromKey(key, 3),
        allocation: await allocation(key, commuteId),
        transactions: const [],
      );

  /// Settings will do this later; there is no repository method for it yet.
  Future<void> changeDefaultRate(int minor) =>
      (db.update(db.categoriesTable)..where((c) => c.id.equals(commuteId)))
          .write(CategoriesTableCompanion(unitRateMinor: Value(minor)));

  group('set', () {
    test('a rate × quantity allocation takes the category default', () async {
      await commutePlan('2026-11');
      expect(
        (await allocation('2026-11', commuteId))!.unitRate,
        const Money(22000),
      );
    });

    test('a given rate wins over the default', () async {
      await commutePlan('2026-11', rate: const Money(25000));
      expect(
        (await allocation('2026-11', commuteId))!.unitRate,
        const Money(25000),
      );
    });

    test('an update without a rate keeps the period rate', () async {
      await commutePlan('2026-11', rate: const Money(25000));
      await changeDefaultRate(30000);
      await repo.set(
        periodKey: '2026-11',
        categoryId: commuteId,
        mode: AllocationMode.fixed,
        value: 200000,
      );
      final row = (await allocation('2026-11', commuteId))!;
      expect(row.value, 200000);
      expect(row.unitRate, const Money(25000));
    });

    test('other kinds never store a rate', () async {
      await repo.set(
        periodKey: '2026-11',
        categoryId: wantsId,
        mode: AllocationMode.percent,
        value: 2000,
        unitRate: const Money(22000),
      );
      expect((await allocation('2026-11', wantsId))!.unitRate, isNull);
    });

    test('a negative rate is refused', () async {
      expect(
        () => commutePlan('2026-11', rate: const Money(-1)),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('setUnitRate', () {
    test('changes only that period', () async {
      await commutePlan('2026-11');
      await commutePlan('2026-12');
      await repo.setUnits('2026-11', commuteId, 8);
      await repo.setUnits('2026-12', commuteId, 8);

      await repo.setUnitRate('2026-12', commuteId, const Money(25000));

      expect(await actualCommute('2026-11'), const Money(176000));
      expect(await actualCommute('2026-12'), const Money(200000));
    });

    test('a negative rate is refused and nothing changes', () async {
      await commutePlan('2026-11');
      expect(
        () => repo.setUnitRate('2026-11', commuteId, const Money(-1)),
        throwsA(isA<ValidationException>()),
      );
      expect(
        (await allocation('2026-11', commuteId))!.unitRate,
        const Money(22000),
      );
    });

    test('a rate of zero is allowed', () async {
      await commutePlan('2026-11');
      await repo.setUnitRate('2026-11', commuteId, Money.zero);
      expect((await allocation('2026-11', commuteId))!.unitRate, Money.zero);
    });

    test(
      'with no allocation, creates a fixed ₱0 plan with that rate',
      () async {
        await repo.setUnitRate('2026-11', commuteId, const Money(25000));
        final row = (await allocation('2026-11', commuteId))!;
        expect(row.mode, AllocationMode.fixed);
        expect(row.value, 0);
        expect(row.units, isNull);
        expect(row.unitRate, const Money(25000));
      },
    );

    test('the database refuses a negative rate too', () async {
      await commutePlan('2026-11');
      expect(
        () => db.customStatement('UPDATE allocations SET unit_rate_minor = -1'),
        throwsA(anything),
      );
    });
  });

  test('copyAllocations carries each period rate, not the default', () async {
    await commutePlan('2026-11', rate: const Money(25000));
    await repo.setUnits('2026-11', commuteId, 8);
    await changeDefaultRate(30000);

    await repo.copyAllocations('2026-11', '2026-12');

    final copy = (await allocation('2026-12', commuteId))!;
    expect(copy.unitRate, const Money(25000));
    expect(copy.units, isNull);
  });

  test('changing the default rate leaves earlier periods unchanged', () async {
    await commutePlan('2026-10');
    await repo.setUnits('2026-10', commuteId, 8);
    await commutePlan('2026-11');
    await repo.setUnits('2026-11', commuteId, 8);
    expect(await actualCommute('2026-10'), const Money(176000));

    await changeDefaultRate(30000);

    expect(await actualCommute('2026-10'), const Money(176000));
    expect(await actualCommute('2026-11'), const Money(176000));
    // Only an allocation created from now on starts at the new default.
    await commutePlan('2026-12');
    expect(
      (await allocation('2026-12', commuteId))!.unitRate,
      const Money(30000),
    );
  });
}
