import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
import 'package:trakki/domain/calculators/income_calculator.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

/// End to end: real repositories feeding the income calculator, to prove
/// past periods keep their income when a source changes.
void main() {
  late AppDatabase db;
  late LocalIncomeSourceRepository sources;
  late LocalPeriodIncomeRepository periods;

  setUp(() {
    db = openTestDatabase();
    final clock = FakeClock();
    sources = LocalIncomeSourceRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    periods = LocalPeriodIncomeRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
  });

  tearDown(() => db.close());

  /// Total income for [key], loaded the way a screen would: every source
  /// including archived ones, and that period's saved entries.
  Future<Money> incomeFor(String key) async => IncomeCalculator.totalIncome(
    period: BudgetPeriod.fromKey(key, 1),
    sources: await sources.watchAll().first,
    periodIncomes: await periods.watchForPeriod(key).first,
    transactions: const [],
  );

  test('changing a daily rate leaves earlier periods unchanged', () async {
    final job = await sources.add(
      name: 'Internship',
      payModel: PayModel.perDay,
      amount: const Money(70000),
      startsInPeriod: '2026-11',
    );
    await periods.ensurePeriod('2026-11');
    await periods.setUnits('2026-11', job.id, 20);
    expect(await incomeFor('2026-11'), const Money(1400000));

    await sources.changeAmount(job.id, const Money(80000));

    expect(await incomeFor('2026-11'), const Money(1400000));
    // The new rate does not reach December either, because December
    // copies November's saved rate. The user changes it per period.
    await periods.ensurePeriod('2026-12');
    await periods.setUnits('2026-12', job.id, 20);
    expect(await incomeFor('2026-12'), const Money(1400000));
    await periods.setAmount('2026-12', job.id, const Money(80000));
    expect(await incomeFor('2026-12'), const Money(1600000));
    expect(await incomeFor('2026-11'), const Money(1400000));
  });

  test('a new source default is used only when there is no history', () async {
    final allowance = await sources.add(
      name: 'Allowance',
      payModel: PayModel.fixed,
      amount: const Money(500000),
      startsInPeriod: '2026-11',
    );
    await sources.changeAmount(allowance.id, const Money(600000));

    await periods.ensurePeriod('2026-11');

    expect(await incomeFor('2026-11'), const Money(600000));
  });

  test('archiving a source keeps its income in earlier periods', () async {
    final allowance = await sources.add(
      name: 'Allowance',
      payModel: PayModel.fixed,
      amount: const Money(500000),
      startsInPeriod: '2026-11',
    );
    final job = await sources.add(
      name: 'Internship',
      payModel: PayModel.perDay,
      amount: const Money(70000),
      startsInPeriod: '2026-11',
    );
    await periods.ensurePeriod('2026-11');
    await periods.setUnits('2026-11', job.id, 20);
    expect(await incomeFor('2026-11'), const Money(1900000));

    await sources.archive(allowance.id, endsInPeriod: '2026-11');

    expect(await incomeFor('2026-11'), const Money(1900000));
    // New periods leave the archived source out.
    await periods.ensurePeriod('2026-12');
    await periods.setUnits('2026-12', job.id, 20);
    expect(await incomeFor('2026-12'), const Money(1400000));
  });

  test('changeAmount and archive never touch period rows', () async {
    final job = await sources.add(
      name: 'Internship',
      payModel: PayModel.perDay,
      amount: const Money(70000),
      startsInPeriod: '2026-11',
    );
    await periods.ensurePeriod('2026-11');
    await periods.setUnits('2026-11', job.id, 20);
    final before = await db.select(db.periodIncomeTable).get();

    await sources.changeAmount(job.id, const Money(90000));
    await sources.archive(job.id, endsInPeriod: '2026-11');

    final after = await db.select(db.periodIncomeTable).get();
    expect(after, before);
  });
}
