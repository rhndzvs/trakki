import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/account_actions.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/domain/validators/account_validator.dart';

import '../test_harness.dart';

/// `AccountActions` and the real account repository.
void main() {
  late AppDatabase db;
  late ProviderContainer c;
  late FakeClock clock;
  late AccountActions actions;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock(DateTime.utc(2026, 11, 20, 12));
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock.call),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    actions = c.read(accountActionsProvider);
  });

  Future<Account> add(String name, int minor) => actions.add(
    name: name,
    iconKey: AccountIconKeys.money,
    amount: Money(minor),
  );

  Future<List<Account>> accounts() =>
      c.read(accountRepositoryProvider).watchAll().first;

  Future<List<AccountCorrection>> corrections() =>
      c.read(accountRepositoryProvider).watchCorrections().first;

  Future<void> receive(String accountId, int minor) => c
      .read(transactionActionsProvider)
      .add(
        TransactionDraft(
          type: TransactionType.income,
          amount: Money(minor),
          occurredOn: DateTime.utc(2026, 11, 5),
          accountId: accountId,
        ),
      );

  Matcher throwsRule(AccountValidationError error) => throwsA(
    isA<AccountValidationException>().having((e) => e.error, 'error', error),
  );

  test('adds an account with a trimmed name, oldest first', () async {
    await add('  Cash ', 10000);
    clock.advance();
    await add('GCash', 0);
    final all = await accounts();
    expect(all.map((a) => a.name), ['Cash', 'GCash']);
    expect(all.first.openingAmount, const Money(10000));
    expect(await corrections(), isEmpty);
  });

  test('refuses a bad name or amount and writes nothing', () async {
    await expectLater(add('', 1), throwsRule(AccountValidationError.nameEmpty));
    await expectLater(
      add('Cash', -1),
      throwsRule(AccountValidationError.amountInvalid),
    );
    expect(await accounts(), isEmpty);
  });

  test('a new amount is saved as the difference, dated today', () async {
    final cash = await add('Cash', 10000);
    await receive(cash.id, 5000);

    await actions.edit(
      cash.id,
      name: 'Wallet',
      iconKey: AccountIconKeys.wallet,
      newAmount: const Money(12000),
    );

    final saved = (await accounts()).single;
    expect(saved.name, 'Wallet');
    expect(saved.iconKey, AccountIconKeys.wallet);
    // The typed start never changes.
    expect(saved.openingAmount, const Money(10000));
    final correction = (await corrections()).single;
    expect(correction.amount, const Money(-3000));
    expect(correction.occurredOn, DateTime.utc(2026, 11, 20));
    // Not income or an expense.
    expect(await db.select(db.transactionsTable).get(), hasLength(1));

    // A second one starts from the corrected amount.
    await actions.edit(
      cash.id,
      name: 'Wallet',
      iconKey: AccountIconKeys.wallet,
      newAmount: const Money(12001),
    );
    expect((await corrections()).map((r) => r.amount.minor).toSet(), {
      -3000,
      1,
    });
  });

  test('no new amount, or the same one, adds no correction', () async {
    final cash = await add('Cash', 10000);
    for (final amount in [null, const Money(10000)]) {
      await actions.edit(
        cash.id,
        name: 'Cash',
        iconKey: AccountIconKeys.bank,
        newAmount: amount,
      );
    }
    expect(await corrections(), isEmpty);
    expect((await accounts()).single.iconKey, AccountIconKeys.bank);
  });

  test('a failed edit changes nothing', () async {
    final cash = await add('Cash', 10000);
    await expectLater(
      actions.edit(
        cash.id,
        name: 'New',
        iconKey: AccountIconKeys.money,
        newAmount: const Money(-1),
      ),
      throwsRule(AccountValidationError.amountInvalid),
    );
    await expectLater(
      actions.edit('gone', name: 'New', iconKey: AccountIconKeys.money),
      throwsStateError,
    );
    expect((await accounts()).single.name, 'Cash');
    expect(await corrections(), isEmpty);
  });

  test('archive and restore keep the amount', () async {
    final cash = await add('Cash', 10000);
    await actions.archive(cash.id);
    expect((await accounts()).single.archived, isTrue);
    await actions.restore(cash.id);
    final saved = (await accounts()).single;
    expect(saved.archived, isFalse);
    expect(saved.openingAmount, const Money(10000));
    expect(await corrections(), isEmpty);
  });
}
