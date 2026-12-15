import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/drift_transaction_runner.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
import 'package:trakki/data/repositories/local_settings_repository.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/usecases/prepare_period.dart';
import 'package:trakki/domain/usecases/save_allocation.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late LocalAllocationRepository allocations;
  late LocalCategoryRepository categories;
  late LocalIncomeSourceRepository sources;
  late PreparePeriod prepare;
  late SaveAllocation save;

  setUp(() {
    db = openTestDatabase();
    final clock = FakeClock();
    allocations = LocalAllocationRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    sources = LocalIncomeSourceRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    final runner = DriftTransactionRunner(db);
    // Today is Nov 3, 2026 with start day 1, so 2026-11 is the current
    // period and 2026-12 is in the future.
    prepare = PreparePeriod(
      transactions: runner,
      settings: LocalSettingsRepository(
        db,
        clock: clock.call,
        uuid: const Uuid(),
      ),
      periodIncome: LocalPeriodIncomeRepository(
        db,
        clock: clock.call,
        uuid: const Uuid(),
      ),
      allocations: allocations,
      clock: clock.call,
    );
    save = SaveAllocation(transactions: runner, allocations: allocations);
  });

  tearDown(() => db.close());

  Future<Category> commute() => categories.add(
    name: 'Commute',
    kind: CategoryKind.rateQuantity,
    iconKey: 'bus',
    colorKey: 'sky',
    unitRate: const Money(22000),
    unitLabel: 'onsite day',
  );

  Future<List<AllocationRow>> rowsFor(String key) async =>
      (await db.select(db.allocationsTable).get())
          .where((r) => r.periodKey == key && r.deletedAt == null)
          .toList();

  group('PreparePeriod', () {
    test('does nothing for a future period', () async {
      await sources.add(
        name: 'Internship',
        payModel: PayModel.perDay,
        amount: const Money(70000),
        startsInPeriod: '2025-01',
      );
      final c = await commute();
      await save(
        periodKey: '2026-11',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 176000,
      );

      for (final key in ['2026-12', '2027-01', '2027-11']) {
        expect((await prepare(key)).copiedFrom, isNull, reason: key);
        expect(await rowsFor(key), isEmpty, reason: key);
      }
      expect(await db.select(db.periodIncomeTable).get(), isEmpty);
    });

    test('the current and earlier periods are still set up', () async {
      await sources.add(
        name: 'Internship',
        payModel: PayModel.perDay,
        amount: const Money(70000),
        startsInPeriod: '2025-01',
      );
      final c = await commute();
      await save(
        periodKey: '2026-11',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 176000,
      );

      expect((await prepare('2026-11')).copiedFrom, isNull);
      expect((await prepare('2026-10')).copiedFrom, '2026-11');
      expect((await prepare('2025-12')).copiedFrom, '2026-10');
      expect(await rowsFor('2025-12'), hasLength(1));
      final incomeKeys = (await db.select(db.periodIncomeTable).get())
          .map((r) => r.periodKey)
          .toSet();
      expect(incomeKeys, {'2026-11', '2026-10', '2025-12'});
    });

    test('creates income rows and copies the nearest plan once', () async {
      await sources.add(
        name: 'Internship',
        payModel: PayModel.perDay,
        amount: const Money(70000),
        startsInPeriod: '2025-01',
      );
      final c = await commute();
      await save(
        periodKey: '2026-12',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 176000,
        setUnits: true,
        units: 8,
      );

      final first = await prepare('2026-11');
      expect(first.copiedFrom, '2026-12');
      final copied = (await rowsFor('2026-11')).single;
      expect(copied.value, 176000);
      expect(copied.units, isNull);
      expect(
        (await db.select(db.periodIncomeTable).get()).single.periodKey,
        '2026-11',
      );

      final second = await prepare('2026-11');
      expect(second.copiedFrom, isNull);
      expect(await rowsFor('2026-11'), hasLength(1));
    });

    test('nothing to copy when no period has a plan', () async {
      final result = await prepare('2026-11');
      expect(result.copiedFrom, isNull);
      expect(await rowsFor('2026-11'), isEmpty);
    });

    test('a period that has its own plan is left alone', () async {
      final c = await commute();
      await save(
        periodKey: '2026-11',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 100,
      );
      await save(
        periodKey: '2026-10',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 999,
      );
      expect((await prepare('2026-11')).copiedFrom, isNull);
      expect((await rowsFor('2026-11')).single.value, 100);
    });
  });

  group('SaveAllocation', () {
    test('creates the allocation and its quantity together', () async {
      final c = await commute();
      await save(
        periodKey: '2026-11',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 176000,
        setUnits: true,
        units: 8,
      );
      final row = (await rowsFor('2026-11')).single;
      expect(row.value, 176000);
      expect(row.units, 8);
    });

    test('a bad quantity saves nothing, not even the allocation', () async {
      final c = await commute();
      await expectLater(
        save(
          periodKey: '2026-11',
          categoryId: c.id,
          mode: AllocationMode.fixed,
          value: 176000,
          setUnits: true,
          units: 40,
        ),
        throwsA(anything),
      );
      expect(await rowsFor('2026-11'), isEmpty);
    });

    test('without setUnits the existing quantity is kept', () async {
      final c = await commute();
      await save(
        periodKey: '2026-11',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 176000,
        setUnits: true,
        units: 8,
      );
      await save(
        periodKey: '2026-11',
        categoryId: c.id,
        mode: AllocationMode.fixed,
        value: 200000,
      );
      final row = (await rowsFor('2026-11')).single;
      expect(row.value, 200000);
      expect(row.units, 8);
    });
  });
}
