import 'package:drift/native.dart' show SqliteException;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/validators/input_validators.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalPeriodIncomeRepository repo;
  late String sourceId;

  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
    repo = LocalPeriodIncomeRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    sourceId =
        (await LocalIncomeSourceRepository(
              db,
              clock: clock.call,
              uuid: const Uuid(),
            ).add(
              name: 'Internship',
              payModel: PayModel.perDay,
              amount: const Money(70000),
            ))
            .id;
  });

  tearDown(() => db.close());

  Future<List<PeriodIncomeRow>> allRows() =>
      db.select(db.periodIncomeTable).get();

  test('setUnits creates an entry the first time', () async {
    final entry = await repo.setUnits('2026-11', sourceId, 20);

    expect(entry.units, 20);
    // No earlier period, so it takes the source's current rate.
    expect(entry.amount, const Money(70000));
    expect(await repo.watchForPeriod('2026-11').first, [entry]);
    expect(await repo.watchForPeriod('2026-12').first, isEmpty);
  });

  test('setUnits again updates the same row', () async {
    final first = await repo.setUnits('2026-11', sourceId, 20);
    clock.advance();

    final second = await repo.setUnits('2026-11', sourceId, 18);

    expect(second.id, first.id);
    expect(second.units, 18);
    final rows = await allRows();
    expect(rows, hasLength(1));
    expect(rows.single.units, 18);
    expect(rows.single.updatedAt, clock.now);
  });

  test('null units are allowed (fixed sources)', () async {
    final entry = await repo.setUnits('2026-11', sourceId, null);
    expect(entry.units, isNull);
  });

  test('units outside 0 to 31 are rejected and nothing is written', () async {
    expect(
      () => repo.setUnits('2026-11', sourceId, 32),
      throwsInputValidation(ValidationError.unitsOutOfRange),
    );
    expect(
      () => repo.setUnits('2026-11', sourceId, -1),
      throwsInputValidation(ValidationError.unitsOutOfRange),
    );
    expect(await allRows(), isEmpty);
  });

  test('remove soft-deletes, then setUnits creates a new live row', () async {
    final first = await repo.setUnits('2026-11', sourceId, 20);
    clock.advance();

    await repo.remove('2026-11', sourceId);
    expect(await repo.watchForPeriod('2026-11').first, isEmpty);

    final again = await repo.setUnits('2026-11', sourceId, 15);
    expect(again.id, isNot(first.id));
    final rows = await allRows();
    expect(rows, hasLength(2));
    expect(rows.singleWhere((r) => r.id == first.id).deletedAt, clock.now);
    expect(await repo.watchForPeriod('2026-11').first, [again]);
  });

  test('remove with no entry does nothing', () async {
    await repo.remove('2026-11', sourceId);
    expect(await allRows(), isEmpty);
  });

  group('ensurePeriod', () {
    late LocalIncomeSourceRepository sources;

    setUp(() {
      sources = LocalIncomeSourceRepository(
        db,
        clock: clock.call,
        uuid: const Uuid(),
      );
    });

    test('falls back to the source amount when there is no history', () async {
      final created = await repo.ensurePeriod('2026-11');

      expect(created, hasLength(1));
      expect(created.single.incomeSourceId, sourceId);
      expect(created.single.amount, const Money(70000));
      expect(created.single.units, isNull);
    });

    test(
      'copies the amount from the previous period, not the source',
      () async {
        await repo.setAmount('2026-11', sourceId, const Money(75000));
        await sources.changeAmount(sourceId, const Money(90000));

        final created = await repo.ensurePeriod('2026-12');

        expect(created.single.amount, const Money(75000));
        expect(created.single.units, isNull);
      },
    );

    test('copies from the latest earlier period across a gap', () async {
      await repo.setAmount('2026-09', sourceId, const Money(60000));
      await repo.setAmount('2026-10', sourceId, const Money(65000));
      await repo.setAmount('2027-01', sourceId, const Money(99000)); // later

      final created = await repo.ensurePeriod('2026-12');

      expect(created.single.amount, const Money(65000));
    });

    test(
      'ignores deleted entries when looking for the previous amount',
      () async {
        await repo.setAmount('2026-10', sourceId, const Money(60000));
        await repo.setAmount('2026-11', sourceId, const Money(65000));
        await repo.remove('2026-11', sourceId);

        final created = await repo.ensurePeriod('2026-12');

        expect(created.single.amount, const Money(60000));
      },
    );

    test('skips archived and deleted sources', () async {
      final archived = await sources.add(
        name: 'Old job',
        payModel: PayModel.fixed,
        amount: const Money(500000),
      );
      await sources.archive(archived.id);
      final deleted = await sources.add(
        name: 'Gone',
        payModel: PayModel.fixed,
        amount: const Money(100000),
      );
      await sources.delete(deleted.id);

      final created = await repo.ensurePeriod('2026-11');

      expect(created.map((e) => e.incomeSourceId), [sourceId]);
    });

    test('creates no duplicates when called twice', () async {
      await repo.ensurePeriod('2026-11');
      final second = await repo.ensurePeriod('2026-11');

      expect(second, isEmpty);
      expect(await allRows(), hasLength(1));
    });

    test('keeps an existing entry as it is', () async {
      await repo.setUnits('2026-11', sourceId, 20);
      await repo.setAmount('2026-11', sourceId, const Money(72000));

      await repo.ensurePeriod('2026-11');

      final entry = (await repo.watchForPeriod('2026-11').first).single;
      expect(entry.amount, const Money(72000));
      expect(entry.units, 20);
    });

    test('adds entries for a source created later', () async {
      await repo.ensurePeriod('2026-11');
      final allowance = await sources.add(
        name: 'Allowance',
        payModel: PayModel.fixed,
        amount: const Money(200000),
      );

      final created = await repo.ensurePeriod('2026-11');

      expect(created.single.incomeSourceId, allowance.id);
      expect(created.single.amount, const Money(200000));
    });
  });

  group('setAmount', () {
    test('changes only that period', () async {
      await repo.setUnits('2026-11', sourceId, 20);
      await repo.setUnits('2026-12', sourceId, 22);
      clock.advance();

      await repo.setAmount('2026-12', sourceId, const Money(80000));

      final nov = (await repo.watchForPeriod('2026-11').first).single;
      final dec = (await repo.watchForPeriod('2026-12').first).single;
      expect(nov.amount, const Money(70000));
      expect(dec.amount, const Money(80000));
      expect(dec.units, 22);
      final decRow = (await allRows()).singleWhere(
        (r) => r.periodKey == '2026-12',
      );
      expect(decRow.updatedAt, clock.now);
    });

    test('creates the entry with empty units when missing', () async {
      final entry = await repo.setAmount('2026-11', sourceId, const Money(1));
      expect(entry.amount, const Money(1));
      expect(entry.units, isNull);
      expect(await allRows(), hasLength(1));
    });

    test('zero is allowed, negative is rejected and nothing changes', () async {
      await repo.setAmount('2026-11', sourceId, Money.zero);
      expect(
        () => repo.setAmount('2026-11', sourceId, const Money(-1)),
        throwsInputValidation(ValidationError.amountNegative),
      );
      expect((await allRows()).single.amountMinor, 0);
    });
  });

  test('the database rejects a negative amount', () async {
    final now = clock.now;
    expect(
      () => db
          .into(db.periodIncomeTable)
          .insert(
            PeriodIncomeTableCompanion.insert(
              id: 'x',
              createdAt: now,
              updatedAt: now,
              periodKey: '2026-11',
              incomeSourceId: sourceId,
              amountMinor: -1,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });
}
