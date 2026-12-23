import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_income_source_repository.dart';
import 'package:trakki/data/repositories/local_period_budget_repository.dart';
import 'package:trakki/data/repositories/local_period_income_repository.dart';
import 'package:trakki/data/repositories/local_transaction_repository.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

/// The batched reads the Overview uses: one query for many periods.
void main() {
  late AppDatabase db;
  late FakeClock clock;
  const uuid = Uuid();

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock(DateTime.utc(2026, 11, 20, 12));
  });

  tearDown(() => db.close());

  test('allocations in a key range, live only', () async {
    final categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
    final allocations = LocalAllocationRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
    final wants = await categories.add(
      name: 'Wants',
      kind: CategoryKind.spending,
      iconKey: 'wallet',
      colorKey: 'pink',
    );
    for (final key in ['2026-08', '2026-09', '2026-10', '2026-11']) {
      await allocations.set(
        periodKey: key,
        categoryId: wants.id,
        mode: AllocationMode.fixed,
        value: 1000,
      );
    }
    await allocations.remove('2026-10', wants.id);

    final rows = await allocations.watchInKeyRange('2026-09', '2026-11').first;
    expect(rows.map((a) => a.periodKey), ['2026-09', '2026-11']);

    final all = await allocations.watchAll().first;
    expect(all.map((a) => a.periodKey), ['2026-08', '2026-09', '2026-11']);
  });

  test('income rows in a key range, and the earliest key', () async {
    final sources = LocalIncomeSourceRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
    final income = LocalPeriodIncomeRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
    expect(await income.watchEarliestKey().first, isNull);
    final job = await sources.add(
      name: 'Job',
      payModel: PayModel.fixed,
      amount: const Money(500000),
      startsInPeriod: '2026-08',
    );
    await income.ensureSource(job.id, fromKey: '2026-08', toKey: '2026-11');
    await income.remove('2026-08', job.id);

    expect(await income.watchEarliestKey().first, '2026-09');
    final rows = await income.watchInKeyRange('2026-10', '2026-12').first;
    expect(rows.map((r) => r.periodKey), ['2026-10', '2026-11']);
  });

  test('period budgets in a key range never creates rows', () async {
    final budgets = LocalPeriodBudgetRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
    await budgets.setAddUnallocatedToSavings('2026-10', false);

    final rows = await budgets.watchInKeyRange('2026-09', '2026-11').first;
    expect(rows.map((b) => b.periodKey), ['2026-10']);
    expect(rows.single.addUnallocatedToSavings, isFalse);
    expect(await db.select(db.periodBudgetsTable).get(), hasLength(1));
  });

  test('the earliest transaction date ignores deleted ones', () async {
    final transactions = LocalTransactionRepository(
      db,
      clock: clock.call,
      uuid: uuid,
    );
    expect(await transactions.watchEarliestDate().first, isNull);
    final first = await transactions.add(
      type: TransactionType.income,
      amount: const Money(1000),
      occurredOn: DateTime.utc(2026, 9, 4),
    );
    await transactions.add(
      type: TransactionType.income,
      amount: const Money(1000),
      occurredOn: DateTime.utc(2026, 10, 7),
    );
    expect(
      await transactions.watchEarliestDate().first,
      DateTime.utc(2026, 9, 4),
    );
    await transactions.delete(first.id);
    expect(
      await transactions.watchEarliestDate().first,
      DateTime.utc(2026, 10, 7),
    );
  });
}
