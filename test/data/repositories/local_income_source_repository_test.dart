import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/validators/input_validators.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalIncomeSourceRepository repo;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    repo = LocalIncomeSourceRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
  });

  tearDown(() => db.close());

  Future<IncomeSourceRow> row(String id) => (db.select(
    db.incomeSourcesTable,
  )..where((t) => t.id.equals(id))).getSingle();

  test('sources added at the same moment come back in id order, not in '
      'the order they were added', () async {
    // The clock does not move, so every created_at ties.
    final added = [
      for (final name in ['A', 'B', 'C', 'D', 'E'])
        await repo.add(
          name: name,
          payModel: PayModel.fixed,
          amount: Money.zero,
          startsInPeriod: '2026-11',
        ),
    ];
    final byId = [for (final s in added) s.id]..sort();
    expect((await repo.watchAll().first).map((s) => s.id), byId);
    expect((await repo.watchActive().first).map((s) => s.id), byId);
  });

  test('adds a per-day source and reads it back', () async {
    final s = await repo.add(
      name: '  Internship ',
      payModel: PayModel.perDay,
      amount: const Money(70000),
      startsInPeriod: '2026-11',
    );

    expect(await repo.getById(s.id), s);
    expect(s.name, 'Internship');
    expect(s.amount, const Money(70000));
    expect((await row(s.id)).payModel, 'per_day');
  });

  test('rename and changeAmount stamp updated_at', () async {
    final s = await repo.add(
      name: 'Allowance',
      payModel: PayModel.fixed,
      amount: const Money(500000),
      startsInPeriod: '2026-11',
    );
    clock.advance();
    await repo.rename(s.id, 'Monthly allowance');
    clock.advance();
    await repo.changeAmount(s.id, const Money(600000));

    final r = await row(s.id);
    expect(r.name, 'Monthly allowance');
    expect(r.amountMinor, 600000);
    expect(r.updatedAt, clock.now);
    expect(r.createdAt, isNot(clock.now));
  });

  group('validation', () {
    test('empty name on add and rename', () async {
      expect(
        () => repo.add(
          name: ' ',
          payModel: PayModel.fixed,
          amount: Money.zero,
          startsInPeriod: '2026-11',
        ),
        throwsInputValidation(ValidationError.nameEmpty),
      );
      final s = await repo.add(
        name: 'Job',
        payModel: PayModel.fixed,
        amount: Money.zero,
        startsInPeriod: '2026-11',
      );
      expect(
        () => repo.rename(s.id, ''),
        throwsInputValidation(ValidationError.nameEmpty),
      );
      expect((await row(s.id)).name, 'Job');
    });

    test('negative amount on add and changeAmount', () async {
      expect(
        () => repo.add(
          name: 'Job',
          payModel: PayModel.fixed,
          amount: const Money(-1),
          startsInPeriod: '2026-11',
        ),
        throwsInputValidation(ValidationError.amountNegative),
      );
      expect(await db.select(db.incomeSourcesTable).get(), isEmpty);
      final s = await repo.add(
        name: 'Job',
        payModel: PayModel.fixed,
        amount: Money.zero,
        startsInPeriod: '2026-11',
      );
      expect(
        () => repo.changeAmount(s.id, const Money(-5)),
        throwsInputValidation(ValidationError.amountNegative),
      );
    });
  });

  test('archive hides from active, unarchive brings it back', () async {
    final a = await repo.add(
      name: 'A',
      payModel: PayModel.fixed,
      amount: Money.zero,
      startsInPeriod: '2026-11',
    );
    clock.advance();
    final b = await repo.add(
      name: 'B',
      payModel: PayModel.fixed,
      amount: Money.zero,
      startsInPeriod: '2026-11',
    );

    await repo.archive(a.id, endsInPeriod: '2026-12');
    expect((await repo.watchActive().first).map((s) => s.id), [b.id]);
    expect((await row(a.id)).archived, isTrue);
    expect((await row(a.id)).endsInPeriod, '2026-12');
    expect((await row(a.id)).startsInPeriod, '2026-11');
    // watchAll still includes it, for past periods.
    expect((await repo.watchAll().first).map((s) => s.id), [a.id, b.id]);

    await repo.unarchive(a.id, startsInPeriod: '2027-03');
    expect((await repo.watchActive().first).map((s) => s.id), [a.id, b.id]);
    final restored = await repo.getById(a.id);
    expect(restored!.startsInPeriod, '2027-03');
    expect(restored.endsInPeriod, isNull);
  });

  test('a last period before the first is refused by the database', () async {
    final a = await repo.add(
      name: 'A',
      payModel: PayModel.fixed,
      amount: Money.zero,
      startsInPeriod: '2026-11',
    );
    await expectLater(
      repo.archive(a.id, endsInPeriod: '2026-10'),
      throwsA(anything),
    );
    expect((await row(a.id)).endsInPeriod, isNull);
  });

  test('a start key that is not YYYY-MM is refused', () async {
    expect(
      () => repo.add(
        name: 'A',
        payModel: PayModel.fixed,
        amount: Money.zero,
        startsInPeriod: '2026-13',
      ),
      throwsFormatException,
    );
  });

  test('soft delete hides the source but keeps the row', () async {
    final s = await repo.add(
      name: 'Old',
      payModel: PayModel.fixed,
      amount: Money.zero,
      startsInPeriod: '2026-11',
    );
    await repo.delete(s.id);

    expect(await repo.getById(s.id), isNull);
    expect(await repo.watchActive().first, isEmpty);
    expect((await row(s.id)).deletedAt, isNotNull);
    expect(() => repo.rename(s.id, 'Back'), throwsStateError);
  });
}
