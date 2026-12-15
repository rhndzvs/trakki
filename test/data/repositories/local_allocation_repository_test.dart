import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/validators/input_validators.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalAllocationRepository repo;
  late LocalCategoryRepository categories;
  late String commuteId;
  late String savingsId;
  late String wantsId;

  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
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
    savingsId = (await categories.add(
      name: 'Savings',
      kind: CategoryKind.savings,
      iconKey: 'piggyBank',
      colorKey: 'pink',
    )).id;
    wantsId = (await categories.add(
      name: 'Wants',
      kind: CategoryKind.spending,
      iconKey: 'shoppingBag',
      colorKey: 'lilac',
    )).id;
  });

  tearDown(() => db.close());

  Future<List<AllocationRow>> allRows() => db.select(db.allocationsTable).get();

  Future<Allocation> percent(
    String categoryId,
    int bp, [
    String key = '2026-11',
  ]) => repo.set(
    periodKey: key,
    categoryId: categoryId,
    mode: AllocationMode.percent,
    value: bp,
  );

  group('set', () {
    test('creates an allocation', () async {
      final a = await percent(savingsId, 3000);

      expect(a.mode, AllocationMode.percent);
      expect(a.basisPoints, 3000);
      expect(a.fixedAmount, isNull);
      expect(await repo.watchForPeriod('2026-11').first, [a]);
    });

    test(
      'again for the same category and period updates the same row',
      () async {
        final first = await percent(savingsId, 3000);
        clock.advance();

        final second = await repo.set(
          periodKey: '2026-11',
          categoryId: savingsId,
          mode: AllocationMode.fixed,
          value: 500000,
        );

        expect(second.id, first.id);
        expect(second.fixedAmount, const Money(500000));
        final rows = await allRows();
        expect(rows, hasLength(1));
        expect(rows.single.mode, 'fixed');
        expect(rows.single.updatedAt, clock.now);
      },
    );

    test('keeps existing units when the value changes', () async {
      await repo.set(
        periodKey: '2026-11',
        categoryId: commuteId,
        mode: AllocationMode.fixed,
        value: 176000,
      );
      await repo.setUnits('2026-11', commuteId, 8);

      final updated = await repo.set(
        periodKey: '2026-11',
        categoryId: commuteId,
        mode: AllocationMode.fixed,
        value: 200000,
      );

      expect(updated.units, 8);
    });

    test('periods are independent', () async {
      await percent(savingsId, 3000, '2026-11');
      await percent(savingsId, 2500, '2026-12');

      expect((await repo.watchForPeriod('2026-11').first).single.value, 3000);
      expect((await repo.watchForPeriod('2026-12').first).single.value, 2500);
    });

    test('allows over 100% in total (checked later by budget logic)', () async {
      await percent(savingsId, 8000);
      await percent(wantsId, 8000);
      expect(await repo.watchForPeriod('2026-11').first, hasLength(2));
    });
  });

  group('validation', () {
    test('percent must be 0 to 10000 basis points', () async {
      expect(
        () => percent(savingsId, 10001),
        throwsInputValidation(ValidationError.percentOutOfRange),
      );
      expect(
        () => percent(savingsId, -1),
        throwsInputValidation(ValidationError.percentOutOfRange),
      );
      await percent(savingsId, 0);
      await percent(wantsId, 10000);
    });

    test('fixed must not be negative', () async {
      expect(
        () => repo.set(
          periodKey: '2026-11',
          categoryId: savingsId,
          mode: AllocationMode.fixed,
          value: -1,
        ),
        throwsInputValidation(ValidationError.fixedNegative),
      );
      expect(await allRows(), isEmpty);
    });

    test('units must be 0 to 31', () async {
      await repo.set(
        periodKey: '2026-11',
        categoryId: commuteId,
        mode: AllocationMode.fixed,
        value: 176000,
      );
      expect(
        () => repo.setUnits('2026-11', commuteId, 32),
        throwsInputValidation(ValidationError.unitsOutOfRange),
      );
      expect(
        () => repo.setUnits('2026-11', commuteId, -1),
        throwsInputValidation(ValidationError.unitsOutOfRange),
      );
      expect((await allRows()).single.units, isNull);
    });

    test('an invalid update leaves the old value', () async {
      await percent(savingsId, 3000);
      await expectLater(
        () => percent(savingsId, 20000),
        throwsA(isA<ValidationException>()),
      );
      expect((await allRows()).single.value, 3000);
    });
  });

  group('setUnits', () {
    test('sets units and stamps updated_at', () async {
      await repo.set(
        periodKey: '2026-11',
        categoryId: commuteId,
        mode: AllocationMode.fixed,
        value: 176000,
      );
      clock.advance();

      await repo.setUnits('2026-11', commuteId, 8);

      final row = (await allRows()).single;
      expect(row.units, 8);
      expect(row.updatedAt, clock.now);
    });

    test('fails when there is no allocation', () async {
      expect(() => repo.setUnits('2026-11', commuteId, 8), throwsStateError);
    });
  });

  test('remove soft-deletes, then set creates a new live row', () async {
    final first = await percent(savingsId, 3000);
    clock.advance();

    await repo.remove('2026-11', savingsId);
    expect(await repo.watchForPeriod('2026-11').first, isEmpty);

    final again = await percent(savingsId, 2000);
    expect(again.id, isNot(first.id));
    final rows = await allRows();
    expect(rows, hasLength(2));
    expect(rows.singleWhere((r) => r.id == first.id).deletedAt, clock.now);
  });

  group('copyAllocations', () {
    setUp(() async {
      await repo.set(
        periodKey: '2026-11',
        categoryId: commuteId,
        mode: AllocationMode.fixed,
        value: 176000,
      );
      await repo.setUnits('2026-11', commuteId, 8);
      await percent(savingsId, 3000);
      await percent(wantsId, 2000);
    });

    test('copies mode and value with new ids and empty units', () async {
      final source = await repo.watchForPeriod('2026-11').first;

      final copied = await repo.copyAllocations('2026-11', '2026-12');

      expect(copied, 3);
      final target = await repo.watchForPeriod('2026-12').first;
      expect(target, hasLength(3));
      for (final t in target) {
        final s = source.singleWhere((x) => x.categoryId == t.categoryId);
        expect(t.mode, s.mode);
        expect(t.value, s.value);
        expect(t.id, isNot(s.id));
        expect(t.units, isNull);
      }
      expect(
        await repo.watchForPeriod('2026-11').first,
        unorderedEquals(source),
      );
    });

    test('does nothing when the target already has allocations', () async {
      await percent(wantsId, 5000, '2026-12');

      final copied = await repo.copyAllocations('2026-11', '2026-12');

      expect(copied, 0);
      final target = await repo.watchForPeriod('2026-12').first;
      expect(target.single.value, 5000);
    });

    test('a target with only deleted allocations counts as empty', () async {
      await percent(wantsId, 5000, '2026-12');
      await repo.remove('2026-12', wantsId);

      expect(await repo.copyAllocations('2026-11', '2026-12'), 3);
    });

    test('ignores deleted allocations in the source', () async {
      await repo.remove('2026-11', wantsId);

      await repo.copyAllocations('2026-11', '2026-12');

      final target = await repo.watchForPeriod('2026-12').first;
      expect(
        target.map((a) => a.categoryId),
        unorderedEquals([commuteId, savingsId]),
      );
    });

    test('skips archived and deleted categories', () async {
      await categories.archive(wantsId);
      await categories.delete(commuteId);

      await repo.copyAllocations('2026-11', '2026-12');

      final target = await repo.watchForPeriod('2026-12').first;
      expect(target.single.categoryId, savingsId);
    });

    test('copying from an empty period copies nothing', () async {
      expect(await repo.copyAllocations('2026-01', '2026-12'), 0);
      expect(await repo.watchForPeriod('2026-12').first, isEmpty);
    });
  });

  group('findNearestPeriodWithAllocations', () {
    Future<String?> nearest(String key) =>
        repo.findNearestPeriodWithAllocations(key);

    test('null when no period has a plan', () async {
      expect(await nearest('2026-11'), isNull);
    });

    test('the period itself when it has a plan', () async {
      await percent(savingsId, 3000, '2026-11');
      await percent(savingsId, 3000, '2026-10');
      expect(await nearest('2026-11'), '2026-11');
    });

    test('the nearer period wins, earlier or later', () async {
      await percent(savingsId, 3000, '2026-08');
      await percent(savingsId, 3000, '2026-12');
      expect(await nearest('2026-11'), '2026-12');
      expect(await nearest('2026-09'), '2026-08');
    });

    test('on a tie the earlier period wins', () async {
      await percent(savingsId, 3000, '2026-12');
      await percent(savingsId, 3000, '2026-10');
      expect(await nearest('2026-11'), '2026-10');
    });

    test('counts months across a year change', () async {
      await percent(savingsId, 3000, '2025-12');
      await percent(savingsId, 3000, '2026-04');
      // Jan 2026 is 1 month after Dec 2025, 3 before Apr 2026.
      expect(await nearest('2026-01'), '2025-12');
    });

    test('ignores deleted allocations', () async {
      await percent(savingsId, 3000, '2026-10');
      await percent(wantsId, 2000, '2026-06');
      await repo.remove('2026-10', savingsId);
      expect(await nearest('2026-11'), '2026-06');
    });

    test('ignores allocations on archived or deleted categories', () async {
      await percent(savingsId, 3000, '2026-10');
      await percent(wantsId, 2000, '2026-12');
      await percent(commuteId, 1000, '2026-03');
      await categories.archive(savingsId);
      await categories.delete(wantsId);
      expect(await nearest('2026-11'), '2026-03');
    });
  });

  test('stored values are integers for both modes', () async {
    await percent(savingsId, 3000);
    await repo.set(
      periodKey: '2026-11',
      categoryId: commuteId,
      mode: AllocationMode.fixed,
      value: 176000,
    );
    final result = await db
        .customSelect('SELECT typeof(value) AS t FROM allocations')
        .get();
    expect(result.map((r) => r.read<String>('t')), everyElement('integer'));
  });
}
