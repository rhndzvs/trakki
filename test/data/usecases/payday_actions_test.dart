import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/income_actions.dart';
import 'package:trakki/domain/usecases/payday_actions.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/domain/validators/transaction_validator.dart';

import '../test_harness.dart';

/// Receiving, "Not yet", skipping, editing, and undoing pay (PRD 6.18).
void main() {
  late AppDatabase db;
  late FakeClock clock;
  late ProviderContainer c;
  late IncomeSource salary;
  final payday = DateTime.utc(2026, 11, 15);

  // The start day defaults to 1. The source is added on Nov 3.
  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock.call),
      ],
    );
    salary = await c
        .read(incomeActionsProvider)
        .add(
          const IncomeSourceDraft(
            name: 'Salary',
            payModel: PayModel.fixed,
            amount: Money(700000),
            startsInPeriod: '2026-11',
            paydays: Paydays.twice(15, 30),
          ),
        );
    clock.now = DateTime.utc(2026, 11, 20, 9);
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  PayDraft draft({
    DateTime? on,
    DateTime? forDay,
    bool noDate = false,
    int minor = 680000,
    String? accountId,
    String? note,
  }) => PayDraft(
    incomeSourceId: salary.id,
    payday: noDate ? null : forDay ?? payday,
    amount: Money(minor),
    occurredOn: on ?? payday,
    accountId: accountId,
    note: note,
  );

  Matcher refused(TransactionValidationError error) => throwsA(
    isA<TransactionValidationException>().having(
      (e) => e.error,
      'error',
      error,
    ),
  );

  Future<List<TransactionRow>> live() async => [
    for (final r in await db.select(db.transactionsTable).get())
      if (r.deletedAt == null) r,
  ];

  Future<List<PaydayAnswer>> answers() =>
      c.read(paydayAnswerRepositoryProvider).watchAll().first;

  test('received pay is income with its source, payday, and account', () async {
    final cash = await c
        .read(accountActionsProvider)
        .add(name: 'Cash', iconKey: 'wallet', amount: Money.zero);
    await c
        .read(paydayActionsProvider)
        .receive(draft(accountId: cash.id, note: '  less tax '));
    final row = (await live()).single;
    expect(
      (row.type, row.amountMinor, row.occurredOn, row.payday, row.note),
      ('income', 680000, '2026-11-15', '2026-11-15', 'less tax'),
    );
    expect((row.incomeSourceId, row.accountId), (salary.id, cash.id));
  });

  test(
    'one payday is received once, also when two taps land together',
    () async {
      final actions = c.read(paydayActionsProvider);
      final results = await Future.wait([
        for (var i = 0; i < 2; i++)
          actions
              .receive(draft())
              .then<Object?>((_) => null, onError: (Object e) => e),
      ]);
      expect(results.whereType<TransactionValidationException>(), hasLength(1));
      expect(await live(), hasLength(1));
      // The database refuses a second one too, whoever writes it.
      await expectLater(
        c
            .read(transactionRepositoryProvider)
            .add(
              type: TransactionType.income,
              amount: const Money(1),
              occurredOn: payday,
              incomeSourceId: salary.id,
              payday: payday,
            ),
        throwsA(anything),
      );
    },
  );

  test('what cannot be received changes nothing', () async {
    final actions = c.read(paydayActionsProvider);
    for (final (bad, error) in [
      (
        draft(forDay: DateTime.utc(2026, 11, 16)),
        TransactionValidationError.notAPayday,
      ),
      (draft(noDate: true), TransactionValidationError.notAPayday),
      (draft(minor: 0), TransactionValidationError.amountNotPositive),
      (
        draft(on: DateTime.utc(2026, 11, 21)),
        TransactionValidationError.futureDate,
      ),
    ]) {
      await expectLater(actions.receive(bad), refused(error));
    }
    expect(await live(), isEmpty);
  });

  test('early pay settles a payday that is still to come', () async {
    await c
        .read(paydayActionsProvider)
        .receive(
          draft(
            forDay: DateTime.utc(2026, 12, 15),
            on: DateTime.utc(2026, 11, 20),
          ),
        );
    expect((await live()).single.payday, '2026-12-15');
    // Nothing is set up for a month that has not started.
    final entries = await db.select(db.periodIncomeTable).get();
    expect({for (final e in entries) e.periodKey}, {'2026-11'});
  });

  test(
    '"Not yet" and "Skip" keep one answer, and receiving clears it',
    () async {
      final actions = c.read(paydayActionsProvider);
      await actions.notYet(salary.id, payday);
      clock.now = DateTime.utc(2026, 11, 21, 9);
      await actions.notYet(salary.id, payday);
      expect((await answers()).single.hiddenOn, DateTime.utc(2026, 11, 21));

      await actions.skip(salary.id, payday);
      expect((await answers()).single.skipped, isTrue);

      await actions.receive(draft());
      expect(await answers(), isEmpty);
      // A late second tap on a received payday leaves no answer behind.
      await actions.notYet(salary.id, payday);
      expect(await answers(), isEmpty);
    },
  );

  test('undone pay can be received again', () async {
    final actions = c.read(paydayActionsProvider);
    for (var i = 0; i < 2; i++) {
      final pay = await actions.receive(draft());
      await c.read(transactionActionsProvider).delete(pay.id);
    }
    await actions.receive(draft());
    expect(await live(), hasLength(1));
  });

  test('editing keeps the source and payday, and it stays income', () async {
    final pay = await c.read(paydayActionsProvider).receive(draft());
    final edit = c.read(transactionActionsProvider).edit;
    await edit(
      pay.id,
      TransactionDraft(
        type: TransactionType.income,
        amount: const Money(700000),
        occurredOn: DateTime.utc(2026, 11, 17),
      ),
    );
    final row = (await live()).single;
    expect((row.amountMinor, row.occurredOn), (700000, '2026-11-17'));
    expect((row.incomeSourceId, row.payday), (salary.id, '2026-11-15'));

    final wants = await c.read(categoryRepositoryProvider).watchAll().first;
    expect(wants, isEmpty);
    await expectLater(
      edit(
        pay.id,
        TransactionDraft(
          type: TransactionType.expense,
          amount: const Money(1),
          occurredOn: payday,
          categoryId: 'any',
        ),
      ),
      refused(TransactionValidationError.payIsIncome),
    );
  });

  test('no set date: any number of times, but never with a payday', () async {
    await c
        .read(incomeActionsProvider)
        .edit(
          salary.id,
          name: 'Salary',
          paydays: Paydays.none,
          accountId: null,
          fixedAmount: const Money(1400000),
        );
    final actions = c.read(paydayActionsProvider);
    await actions.receive(draft(noDate: true));
    await actions.receive(draft(noDate: true));
    expect(await live(), hasLength(2));
    await expectLater(
      actions.receive(draft()),
      refused(TransactionValidationError.notAPayday),
    );
  });
}
