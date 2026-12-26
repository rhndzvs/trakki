import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/drift_transaction_runner.dart';
import 'package:trakki/data/repositories/local_account_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/repositories/local_transaction_repository.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/domain/validators/transaction_validator.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late LocalCategoryRepository categories;
  late LocalAccountRepository accounts;
  late LocalTransactionRepository repository;
  late TransactionActions actions;
  late String wantsId;
  late String commuteId;

  // The fake clock is Nov 3, 2026, 09:00 UTC.
  final today = DateTime.utc(2026, 11, 3);

  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
    categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    accounts = LocalAccountRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    repository = LocalTransactionRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    actions = TransactionActions(
      transactions: DriftTransactionRunner(db),
      repository: repository,
      categories: categories,
      accounts: accounts,
      clock: clock.call,
    );
    wantsId = (await categories.add(
      name: 'Wants',
      kind: CategoryKind.spending,
      iconKey: 'shoppingBag',
      colorKey: 'lilac',
    )).id;
    commuteId = (await categories.add(
      name: 'Commute',
      kind: CategoryKind.rateQuantity,
      iconKey: 'bus',
      colorKey: 'sky',
      unitRate: const Money(22000),
      unitLabel: 'onsite day',
    )).id;
  });

  tearDown(() => db.close());

  Matcher throwsRule(TransactionValidationError error) => throwsA(
    isA<TransactionValidationException>().having(
      (e) => e.error,
      'error',
      error,
    ),
  );

  Future<List<TransactionRow>> liveRows() async =>
      (await db.select(db.transactionsTable).get())
          .where((r) => r.deletedAt == null)
          .toList();

  TransactionDraft wants(
    int minor, {
    DateTime? on,
    String? note,
    String? accountId,
  }) => TransactionDraft(
    type: TransactionType.expense,
    amount: Money(minor),
    occurredOn: on ?? today,
    categoryId: wantsId,
    note: note,
    accountId: accountId,
  );

  Future<String> addAccount(String name) async => (await accounts.add(
    name: name,
    iconKey: 'wallet',
    openingAmount: Money.zero,
  )).id;

  test('saves the account, and an edit can change or remove it', () async {
    final cash = await addAccount('Cash');
    final gcash = await addAccount('GCash');
    final added = await actions.add(wants(100, accountId: cash));
    expect(added.accountId, cash);

    await actions.edit(added.id, wants(100, accountId: gcash));
    expect((await repository.getById(added.id))!.accountId, gcash);
    await actions.edit(added.id, wants(100));
    expect((await repository.getById(added.id))!.accountId, isNull);
  });

  test(
    'refuses an archived or missing account, but an edit keeps its own',
    () async {
      final cash = await addAccount('Cash');
      final added = await actions.add(wants(100, accountId: cash));
      await accounts.setArchived(cash, archived: true);

      await expectLater(
        actions.add(wants(100, accountId: cash)),
        throwsRule(TransactionValidationError.archivedAccount),
      );
      await expectLater(
        actions.add(wants(100, accountId: 'gone')),
        throwsRule(TransactionValidationError.accountNotFound),
      );
      await actions.edit(added.id, wants(200, accountId: cash));
      expect((await liveRows()).single.amountMinor, 200);
    },
  );

  test(
    'watchWithAccount gives live ones only, the last logged first',
    () async {
      final cash = await addAccount('Cash');
      await actions.add(wants(1));
      final old = await actions.add(wants(2, accountId: cash));
      clock.advance();
      // Logged later, though its date is earlier.
      await actions.add(
        wants(3, accountId: cash, on: DateTime.utc(2026, 10, 1)),
      );
      Future<List<int>> amounts() async => [
        for (final t in await repository.watchWithAccount().first)
          t.amount.minor,
      ];
      expect(await amounts(), [3, 2]);
      await actions.delete(old.id);
      expect(await amounts(), [3]);
    },
  );

  test('adds an expense with a trimmed note', () async {
    final added = await actions.add(wants(25000, note: '  Lunch  '));
    expect(added.note, 'Lunch');
    expect((await liveRows()).single.amountMinor, 25000);
  });

  test('a blank note is saved as no note', () async {
    final added = await actions.add(wants(100, note: '   '));
    expect(added.note, isNull);
  });

  test('refuses a rate × quantity category, a future date, a long note, '
      'and an archived category, writing nothing', () async {
    await expectLater(
      actions.add(
        TransactionDraft(
          type: TransactionType.expense,
          amount: const Money(100),
          occurredOn: today,
          categoryId: commuteId,
        ),
      ),
      throwsRule(TransactionValidationError.rateQuantityCategory),
    );
    await expectLater(
      actions.add(wants(100, on: DateTime.utc(2026, 11, 4))),
      throwsRule(TransactionValidationError.futureDate),
    );
    await expectLater(
      actions.add(wants(100, note: 'a' * 201)),
      throwsRule(TransactionValidationError.noteTooLong),
    );
    await categories.archive(wantsId);
    await expectLater(
      actions.add(wants(100)),
      throwsRule(TransactionValidationError.archivedCategory),
    );
    expect(await liveRows(), isEmpty);
  });

  test('a deleted category is not found', () async {
    await categories.delete(wantsId);
    await expectLater(
      actions.add(wants(100)),
      throwsRule(TransactionValidationError.categoryNotFound),
    );
  });

  test('edit changes type, amount, category, date, and note', () async {
    final savingsId = (await categories.add(
      name: 'Savings',
      kind: CategoryKind.savings,
      iconKey: 'piggyBank',
      colorKey: 'pink',
    )).id;
    final added = await actions.add(wants(100, note: 'Coffee'));

    await actions.edit(
      added.id,
      TransactionDraft(
        type: TransactionType.expense,
        amount: const Money(5000),
        occurredOn: DateTime.utc(2026, 10, 30),
        categoryId: savingsId,
        note: 'Deposit',
      ),
    );
    final edited = (await repository.getById(added.id))!;
    expect(edited.amount, const Money(5000));
    expect(edited.categoryId, savingsId);
    expect(edited.occurredOn, DateTime.utc(2026, 10, 30));
    expect(edited.note, 'Deposit');

    await actions.edit(
      added.id,
      TransactionDraft(
        type: TransactionType.income,
        amount: const Money(5000),
        occurredOn: today,
      ),
    );
    final income = (await repository.getById(added.id))!;
    expect(income.type, TransactionType.income);
    expect(income.categoryId, isNull);
    expect(income.note, isNull);
  });

  test('an edit may keep a category archived since', () async {
    final added = await actions.add(wants(100));
    await categories.archive(wantsId);
    await actions.edit(added.id, wants(200));
    expect((await repository.getById(added.id))!.amount, const Money(200));
  });

  test('a refused edit leaves the transaction as it was', () async {
    final added = await actions.add(wants(100));
    await expectLater(
      actions.edit(added.id, wants(0)),
      throwsRule(TransactionValidationError.amountNotPositive),
    );
    expect((await repository.getById(added.id))!.amount, const Money(100));
  });

  test('delete is a soft delete', () async {
    final added = await actions.add(wants(100));
    await actions.delete(added.id);
    expect(await repository.getById(added.id), isNull);
    final row = (await db.select(db.transactionsTable).get()).single;
    expect(row.deletedAt, isNotNull);
  });

  test('editing a deleted transaction fails', () async {
    final added = await actions.add(wants(100));
    await actions.delete(added.id);
    await expectLater(actions.edit(added.id, wants(200)), throwsStateError);
  });
}
