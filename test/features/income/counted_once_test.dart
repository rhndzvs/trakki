import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/usecases/payday_actions.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/features/accounts/presentation/providers/account_providers.dart';
import 'package:trakki/features/budget/presentation/providers/budget_summary_provider.dart';
import 'package:trakki/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:trakki/features/shell/presentation/providers/period_providers.dart';
import 'package:trakki/features/transactions/presentation/providers/transaction_providers.dart';

import '../../data/test_harness.dart';
import '../../support/fake_backup_file_service.dart';

/// One salary never counts twice: as what a source is expected to pay, and
/// again as received money. Read from the same providers the screens use.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeClock clock;
  late FakeBackupFileService files;
  late ProviderContainer c;

  // The start day defaults to 1.
  setUp(() {
    final db = openTestDatabase();
    clock = FakeClock(DateTime.utc(2026, 12, 1, 9));
    files = FakeBackupFileService();
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock.call),
        backupFileServiceProvider.overrideWithValue(files),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
  });

  void openScreens() {
    c
      ..listen(budgetSummaryProvider, (_, _) {})
      ..listen(dashboardSummaryProvider, (_, _) {})
      ..listen(activityViewProvider, (_, _) {})
      ..listen(accountsViewProvider, (_, _) {});
  }

  /// Moves to [day] of December and lets every screen catch up.
  Future<void> settle(int day) async {
    clock.now = DateTime.utc(2026, 12, day, 9);
    c.invalidate(todayProvider);
    for (var i = 0; i < 10; i++) {
      await pumpEventQueue();
    }
  }

  /// The income column of the CSV, added up in centavos.
  Future<int> csvIncome() async {
    await c.read(exportTransactionsCsvProvider)();
    if (files.shared.isEmpty) {
      return 0;
    }
    final rows = files.shared.last.text.split('\r\n').skip(1);
    return [
      for (final row in rows)
        if (row.contains(',income,'))
          int.parse(row.split(',')[3].replaceAll('.', '')),
    ].fold<int>(0, (a, b) => a + b);
  }

  Future<IncomeSource> addSalary(String accountId) => c
      .read(incomeActionsProvider)
      .add(
        IncomeSourceDraft(
          name: 'Salary',
          payModel: PayModel.fixed,
          amount: const Money(700000),
          startsInPeriod: '2026-12',
          paydays: const Paydays.twice(15, 30),
          accountId: accountId,
        ),
      );

  test('the worked example of the plan, cell by cell', () async {
    final gcash = await c
        .read(accountActionsProvider)
        .add(name: 'GCash', iconKey: 'wallet', amount: const Money(50000));
    final salary = await addSalary(gcash.id);
    openScreens();

    Future<void> expectRow(
      int day, {
      required int planned,
      required int received,
      required int inGcash,
      required List<int> cards,
    }) async {
      await settle(day);
      final reason = 'Dec $day';
      final home = c.read(dashboardSummaryProvider).requireValue;
      final budget = c.read(budgetSummaryProvider).requireValue;
      expect(budget.summary.totalIncome, Money(planned), reason: reason);
      expect(home.summary.totalIncome, Money(planned), reason: reason);
      expect(home.summary.incomeSeries, [Money(planned)], reason: reason);
      expect(home.balance.income, Money(received), reason: reason);
      expect(
        c.read(activityViewProvider).requireValue.summary.income,
        Money(received),
        reason: reason,
      );
      expect(await csvIncome(), received, reason: reason);
      expect(home.balance.total, Money(inGcash), reason: reason);
      expect(
        c.read(accountsViewProvider).requireValue.balances.total,
        Money(inGcash),
        reason: reason,
      );
      expect(
        [for (final p in home.paydays.schedule.waiting()) p.date.day],
        cards,
        reason: reason,
      );
    }

    Future<Transaction> receive(int day, int minor) => c
        .read(paydayActionsProvider)
        .receive(
          PayDraft(
            incomeSourceId: salary.id,
            payday: DateTime.utc(2026, 12, day),
            amount: Money(minor),
            occurredOn: DateTime.utc(2026, 12, day),
            accountId: gcash.id,
          ),
        );

    await expectRow(
      1,
      planned: 1400000,
      received: 0,
      inGcash: 50000,
      cards: [],
    );

    clock.now = DateTime.utc(2026, 12, 5, 9);
    await c
        .read(transactionActionsProvider)
        .add(
          TransactionDraft(
            type: TransactionType.income,
            amount: const Money(100000),
            occurredOn: DateTime.utc(2026, 12, 5),
            accountId: gcash.id,
          ),
        );
    await expectRow(
      5,
      planned: 1500000,
      received: 100000,
      inGcash: 150000,
      cards: [],
    );

    await expectRow(
      15,
      planned: 1500000,
      received: 100000,
      inGcash: 150000,
      cards: [15],
    );
    final first = await receive(15, 680000);
    await expectRow(
      15,
      planned: 1500000,
      received: 780000,
      inGcash: 830000,
      cards: [],
    );

    clock.now = DateTime.utc(2026, 12, 20, 9);
    await c.read(transactionActionsProvider).delete(first.id);
    await expectRow(
      20,
      planned: 1500000,
      received: 100000,
      inGcash: 150000,
      cards: [15],
    );

    await receive(15, 680000);
    await expectRow(
      20,
      planned: 1500000,
      received: 780000,
      inGcash: 830000,
      cards: [],
    );

    clock.now = DateTime.utc(2026, 12, 30, 9);
    await receive(30, 700000);
    await expectRow(
      30,
      planned: 1500000,
      received: 1480000,
      inGcash: 1530000,
      cards: [],
    );
  });

  test('whatever happens to received pay, the plan never moves, and Home is '
      'exactly the money that came in', () async {
    final random = Random(7);
    final gcash = await c
        .read(accountActionsProvider)
        .add(name: 'GCash', iconKey: 'wallet', amount: Money.zero);
    final salary = await addSalary(gcash.id);
    clock.now = DateTime.utc(2026, 12, 31, 9);
    openScreens();

    final received = <int, Transaction>{};
    var gifts = 0;
    for (var step = 0; step < 40; step++) {
      final day = random.nextBool() ? 15 : 30;
      final minor = 1 + random.nextInt(900000);
      final pay = received[day];
      final draft = PayDraft(
        incomeSourceId: salary.id,
        payday: DateTime.utc(2026, 12, day),
        amount: Money(minor),
        occurredOn: DateTime.utc(2026, 12, 1 + random.nextInt(31)),
        accountId: random.nextBool() ? gcash.id : null,
      );
      final transactions = c.read(transactionActionsProvider);
      if (random.nextInt(6) == 0) {
        gifts += minor;
        await transactions.add(draft.transaction);
      } else if (pay == null) {
        received[day] = await c.read(paydayActionsProvider).receive(draft);
      } else if (random.nextBool()) {
        await transactions.edit(pay.id, draft.transaction);
        received[day] = pay.copyWith(amount: draft.amount);
      } else {
        await transactions.delete(pay.id);
        received.remove(day);
      }

      await settle(31);
      final pays = received.values.fold(0, (sum, t) => sum + t.amount.minor);
      final home = c.read(dashboardSummaryProvider).requireValue;
      final budget = c.read(budgetSummaryProvider).requireValue.summary;
      expect(budget.totalIncome, Money(1400000 + gifts), reason: '$step');
      expect(budget.oneOffIncome, Money(gifts), reason: '$step');
      expect(home.summary.totalIncome, budget.totalIncome, reason: '$step');
      expect(home.balance.income, Money(pays + gifts), reason: '$step');
    }
  });
}
