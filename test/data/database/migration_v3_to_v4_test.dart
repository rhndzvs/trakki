import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';

import '../../support/screen_numbers.dart';
import 'migration_harness.dart';

/// From a file the schema 3 app wrote to schema 4, which adds accounts. Old
/// transactions have no account, so none of them may move one.
void main() {
  const current = AppDatabase.currentSchemaVersion;
  late File file;

  setUp(() => file = copyOfFixture(3));

  Rows upgraded(Rows rows) => withCostsAsExpenses(withoutAccounts(rows));

  test('the saved file really is schema 3 with data in every table', () async {
    final rows = await readFile(file, version: 3);
    for (final table in tablesOf(3)) {
      expect(rows[table], isNotEmpty, reason: table);
    }
    expect(rows['app_settings']!.single['theme_mode'], 'dark');
    expect(rows['transactions']!.first, isNot(contains('account_id')));
  });

  test('the upgrade keeps every value of every row', () async {
    final before = await readFile(file, version: 3);

    await session(file, (db, _) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    final after = await readFile(file, version: current);
    expect(after, upgraded(before));
    expect(after['transactions']!.map((t) => t['account_id']).toSet(), {null});
  });

  test('every number on Budget and Home is what the old app showed', () async {
    final numbers = await session(
      file,
      (_, c) => screenNumbers(c, migrationClock.call),
    );
    expect(
      numbers,
      withMoreTransactions(fixtureText(3, 'screen_numbers_v3.txt')),
    );
  });

  test('an account added after the upgrade holds exactly the typed amount, '
      'also on the next start', () async {
    await session(
      file,
      (_, c) => c
          .read(accountActionsProvider)
          .add(
            name: 'GCash',
            iconKey: AccountIconKeys.deviceMobile,
            amount: const Money(123456),
          ),
    );
    await session(file, (db, c) async {
      expect(await db.select(db.transactionsTable).get(), isNotEmpty);
      final accounts = c.read(accountRepositoryProvider);
      final balances = AccountBalances.from(
        accounts: await accounts.watchAll().first,
        corrections: await accounts.watchCorrections().first,
        transactions: await c
            .read(transactionRepositoryProvider)
            .watchInRange(DateTime.utc(2000), DateTime.utc(2100))
            .first,
        transfers: const [],
        period: BudgetPeriod.fromKey('2026-11', 3),
      );
      expect(balances.total, const Money(123456));
      expect(balances.change, Money.zero);
      // And accounts change no number that was there before.
      expect(
        await screenNumbers(c, migrationClock.call),
        withMoreTransactions(fixtureText(3, 'screen_numbers_v3.txt')),
      );
    });
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await readFile(file, version: 3);
    final dying = DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    // The steps had run, and none of them is left.
    expect(dying.columns, isNotNull);
    expect(await tableNames(file, version: 3), isNot(contains('accounts')));
    expect(await readFile(file, version: 3), before);

    await session(file, (db, _) => db.customSelect('SELECT 1').get());
    expect(await readFile(file, version: current), upgraded(before));
  });

  test('an app older than the file refuses it and changes nothing', () async {
    const newerVersion = current + 1;
    await session(file, (db, _) => db.customSelect('SELECT 1').get());
    final newer = NativeDatabase(file);
    await newer.ensureOpen(const AsIs(newerVersion));
    await newer.close();
    final before = await readFile(file, version: newerVersion);

    final db = AppDatabase(NativeDatabase(file));
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(isA<UnsupportedError>()),
    );
    await db.close();

    expect(await readFile(file, version: newerVersion), before);
  });

  test('a backup made by the old app restores in full, with no accounts, '
      'and replaces the ones on the phone', () async {
    final text = fixtureText(3, 'backup_v3.json');
    final c = newPhone();
    await c
        .read(accountActionsProvider)
        .add(
          name: 'Cash',
          iconKey: AccountIconKeys.money,
          amount: const Money(500),
        );

    final picked = c.read(restoreBackupProvider).check(text);
    await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    final v3 = (jsonDecode(text) as JsonMap)['tables']! as JsonMap;
    final restored = await c.read(backupReaderProvider).readAll();
    expect(restored.schemaVersion, current);
    expect(
      restored.toJson()['tables'],
      withCostsAsExpensesJson(withoutAccountsJson(v3)),
    );
    expect(
      await screenNumbers(c, migrationClock.call),
      withMoreTransactions(fixtureText(3, 'screen_numbers_v3.txt')),
    );
  });
}
