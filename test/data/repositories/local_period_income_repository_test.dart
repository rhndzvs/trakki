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
}
