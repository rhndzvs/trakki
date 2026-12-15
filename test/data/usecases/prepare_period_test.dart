import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/drift_transaction_runner.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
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
    prepare = PreparePeriod(
      transactions: runner,
      periodIncome: LocalPeriodIncomeRepository(
        db,
        clock: clock.call,
        uuid: const Uuid(),
      ),
      allocations: allocations,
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
    test('creates income rows and copies the nearest plan once', () async {
      await sources.add(
        name: 'Internship',
        payModel: PayModel.perDay,
        amount: const Money(70000),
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
