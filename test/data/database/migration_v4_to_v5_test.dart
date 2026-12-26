import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/transfer.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';

import '../../support/screen_numbers.dart';
import 'migration_harness.dart';

/// From a file the schema 4 app wrote to schema 5, which adds transfers.
/// No old row may change, and no account may hold another amount.
void main() {
  const current = AppDatabase.currentSchemaVersion;
  late File file;

  setUp(() => file = copyOfFixture(4));

  Rows upgraded(Rows rows) =>
      withCostsAsExpenses({...rows, BackupTables.transfers: []});

  Future<AccountBalances> balances(ProviderContainer c) async {
    final accounts = c.read(accountRepositoryProvider);
    return AccountBalances.from(
      accounts: await accounts.watchAll().first,
      corrections: await accounts.watchCorrections().first,
      transactions: await c
          .read(transactionRepositoryProvider)
          .watchWithAccount()
          .first,
      transfers: await c.read(transferRepositoryProvider).watchAll().first,
      period: BudgetPeriod.fromKey('2026-11', 3),
    );
  }

  /// What the fixture's accounts held in the schema 4 app.
  Map<String, int> amounts(AccountBalances b) => {
    for (final a in b.all) a.account.name: a.amount.minor,
  };
  const held = {'Cash': 185050, 'GCash': -10000, 'Old bank': 7500};

  test('the saved file really is schema 4 with data in every table', () async {
    final rows = await readFile(file, version: 4);
    for (final table in tablesOf(4)) {
      expect(rows[table], isNotEmpty, reason: table);
    }
    expect(
      rows['transactions']!.where((t) => t['account_id'] != null),
      isNotEmpty,
    );
    expect(await tableNames(file, version: 4), isNot(contains('transfers')));
  });

  test('the upgrade keeps every value of every row', () async {
    final before = await readFile(file, version: 4);

    await session(file, (db, _) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    expect(await readFile(file, version: current), upgraded(before));
  });

  test('every number and every account is what the old app showed', () async {
    await session(file, (_, c) async {
      expect(
        await screenNumbers(c, migrationClock.call),
        withMoreTransactions(fixtureText(4, 'screen_numbers_v4.txt')),
      );
      final b = await balances(c);
      expect(amounts(b), held);
      expect(b.total, const Money(175050));
    });
  });

  test('a transfer after the upgrade moves only its two accounts, also on '
      'the next start', () async {
    final change = await session(file, (_, c) async {
      final before = await balances(c);
      final ids = {for (final a in before.all) a.account.name: a.account.id};
      await c
          .read(transferActionsProvider)
          .add(
            TransferDraft(
              fromId: ids['Cash'],
              toId: ids['GCash'],
              amount: const Money(15000),
              occurredOn: DateTime.utc(2026, 11, 19),
            ),
          );
      return before.change;
    });
    await session(file, (_, c) async {
      final b = await balances(c);
      expect(amounts(b), {'Cash': 170050, 'GCash': 5000, 'Old bank': 7500});
      expect(b.total, const Money(175050));
      expect(b.change, change);
      expect(
        await screenNumbers(c, migrationClock.call),
        withMoreTransactions(fixtureText(4, 'screen_numbers_v4.txt')),
      );
    });
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await readFile(file, version: 4);
    final dying = DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    // The steps had run, and none of them is left.
    expect(dying.columns, isNotNull);
    expect(await tableNames(file, version: 4), isNot(contains('transfers')));
    expect(await readFile(file, version: 4), before);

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

  test('a backup made by the old app restores in full', () async {
    final text = fixtureText(4, 'backup_v4.json');
    final c = newPhone();

    final picked = c.read(restoreBackupProvider).check(text);
    await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    final v4 = (jsonDecode(text) as JsonMap)['tables']! as JsonMap;
    final restored = await c.read(backupReaderProvider).readAll();
    expect(restored.schemaVersion, current);
    expect(
      restored.toJson()['tables'],
      withCostsAsExpensesJson({...v4, 'transfers': <Object?>[]}),
    );
    expect(amounts(await balances(c)), held);
    expect(
      await screenNumbers(c, migrationClock.call),
      withMoreTransactions(fixtureText(4, 'screen_numbers_v4.txt')),
    );
  });
}
