import 'package:drift/native.dart' show SqliteException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/transfer.dart';
import 'package:trakki/domain/usecases/transfer_actions.dart';
import 'package:trakki/domain/validators/transfer_validator.dart';

import '../test_harness.dart';

/// `TransferActions` and the real transfer repository.
void main() {
  late AppDatabase db;
  late ProviderContainer c;
  late FakeClock clock;
  late TransferActions actions;
  late String cash;
  late String gcash;

  setUp(() async {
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
    actions = c.read(transferActionsProvider);
    Future<String> account(String name) async =>
        (await c
                .read(accountActionsProvider)
                .add(
                  name: name,
                  iconKey: AccountIconKeys.wallet,
                  amount: const Money(100000),
                ))
            .id;
    cash = await account('Cash');
    gcash = await account('GCash');
  });

  TransferDraft draft({
    String? from,
    String? to,
    int minor = 30000,
    DateTime? on,
  }) => TransferDraft(
    fromId: from ?? gcash,
    toId: to ?? cash,
    amount: Money(minor),
    occurredOn: on ?? DateTime.utc(2026, 11, 18),
  );

  Future<List<Transfer>> all() =>
      c.read(transferRepositoryProvider).watchAll().first;

  Matcher throwsRule(TransferValidationError error) => throwsA(
    isA<TransferValidationException>().having((e) => e.error, 'error', error),
  );

  test('adds a transfer, and never a transaction', () async {
    await actions.add(draft());
    final saved = (await all()).single;
    expect(saved.fromAccountId, gcash);
    expect(saved.toAccountId, cash);
    expect(saved.amount, const Money(30000));
    expect(saved.occurredOn, DateTime.utc(2026, 11, 18));
    expect(saved.loggedAt, clock.now);
    expect(await db.select(db.transactionsTable).get(), isEmpty);
  });

  test('may take more than the account holds', () async {
    await actions.add(draft(minor: 999999));
    expect(await all(), hasLength(1));
  });

  test('lists newest day first, then the last one logged', () async {
    final a = await actions.add(draft());
    clock.advance();
    final b = await actions.add(draft());
    clock.advance();
    final older = await actions.add(draft(on: DateTime.utc(2026, 11, 1)));
    expect((await all()).map((t) => t.id), [b.id, a.id, older.id]);
  });

  test('refuses a broken rule and writes nothing', () async {
    for (final (bad, error) in [
      (draft(minor: 0), TransferValidationError.amountNotPositive),
      (draft(to: gcash), TransferValidationError.sameAccount),
      (draft(to: 'gone'), TransferValidationError.accountNotFound),
      (
        draft(on: DateTime.utc(2026, 11, 21)),
        TransferValidationError.futureDate,
      ),
    ]) {
      await expectLater(actions.add(bad), throwsRule(error));
    }
    expect(await all(), isEmpty);
  });

  test('edit changes every field and keeps the id', () async {
    final saved = await actions.add(draft());
    clock.advance();
    await actions.edit(
      saved.id,
      draft(from: cash, to: gcash, minor: 5, on: DateTime.utc(2026, 11, 2)),
    );
    final edited = (await all()).single;
    expect(edited.id, saved.id);
    expect(edited.fromAccountId, cash);
    expect(edited.toAccountId, gcash);
    expect(edited.amount, const Money(5));
    expect(edited.occurredOn, DateTime.utc(2026, 11, 2));
    expect(edited.loggedAt, saved.loggedAt);
    final row = (await db.select(db.transfersTable).get()).single;
    expect(row.updatedAt, clock.now);

    await expectLater(actions.edit('gone', draft()), throwsStateError);
  });

  test('an account archived since stays allowed, for that transfer '
      'only', () async {
    final saved = await actions.add(draft());
    await c.read(accountActionsProvider).archive(cash);

    await actions.edit(saved.id, draft(minor: 7));
    expect((await all()).single.amount, const Money(7));
    await expectLater(
      actions.add(draft()),
      throwsRule(TransferValidationError.archivedAccount),
    );
  });

  test('delete is a soft delete', () async {
    final saved = await actions.add(draft());
    await actions.delete(saved.id);
    expect(await all(), isEmpty);
    final row = (await db.select(db.transfersTable).get()).single;
    expect(row.deletedAt, clock.now);
    await expectLater(actions.delete(saved.id), throwsStateError);
    await expectLater(actions.edit(saved.id, draft()), throwsStateError);
  });

  test('a correction after a transfer saves the right difference', () async {
    await actions.add(draft()); // GCash 70000, Cash 130000
    await c
        .read(accountActionsProvider)
        .edit(
          gcash,
          name: 'GCash',
          iconKey: AccountIconKeys.wallet,
          newAmount: const Money(70100),
        );
    final corrections = await c
        .read(accountRepositoryProvider)
        .watchCorrections()
        .first;
    expect(corrections.single.amount, const Money(100));
  });

  test('the database itself refuses a zero amount and the same account '
      'twice', () async {
    final repository = c.read(transferRepositoryProvider);
    for (final (to, minor) in [(cash, 0), (gcash, 100)]) {
      await expectLater(
        repository.add(
          fromAccountId: gcash,
          toAccountId: to,
          amount: Money(minor),
          occurredOn: DateTime.utc(2026, 11, 18),
        ),
        throwsA(isA<SqliteException>()),
      );
    }
  });
}
