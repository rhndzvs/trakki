import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/calculators/account_balances.dart';
import 'package:trakki/domain/calculators/payday_schedule.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/models/paydays.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';

import '../../support/screen_numbers.dart';
import 'migration_harness.dart';

/// From a file the schema 6 app wrote to schema 7, which adds paydays. No
/// old row, budget, or account amount may change, and nothing may ask about
/// a payday from before the update.
void main() {
  const current = AppDatabase.currentSchemaVersion;
  const keys = ['2026-07', '2026-08', ...seededKeys];
  late File file;

  setUp(() => file = copyOfFixture(6));

  Future<String> numbers(ProviderContainer c) =>
      screenNumbers(c, migrationClock.call, keys: keys);

  final expectedNumbers = fixtureText(6, 'screen_numbers_v6.txt');

  Future<Map<String, int>> amounts(ProviderContainer c) async {
    final accounts = c.read(accountRepositoryProvider);
    final balances = AccountBalances.from(
      accounts: await accounts.watchAll().first,
      corrections: await accounts.watchCorrections().first,
      transactions: await c
          .read(transactionRepositoryProvider)
          .watchWithAccount()
          .first,
      transfers: await c.read(transferRepositoryProvider).watchAll().first,
      period: BudgetPeriod.fromKey('2026-11', 3),
    );
    return {for (final a in balances.all) a.account.name: a.amount.minor};
  }

  /// The same sums straight from the old rows, without the app's own math.
  Map<String, int> amountsIn(Rows rows) {
    int sum(String table, String column, Object? id, [String? type]) => [
      for (final r in rows[table]!)
        if (r['deleted_at'] == null &&
            r[column] == id &&
            (type == null || r['type'] == type))
          r['amount_minor']! as int,
    ].fold(0, (a, b) => a + b);
    return {
      for (final a in rows['accounts']!)
        if (a['deleted_at'] == null)
          a['name']! as String:
              (a['opening_amount_minor']! as int) +
              sum('account_corrections', 'account_id', a['id']) +
              sum('transactions', 'account_id', a['id'], 'income') -
              sum('transactions', 'account_id', a['id'], 'expense') +
              sum('transfers', 'to_account_id', a['id']) -
              sum('transfers', 'from_account_id', a['id']),
    };
  }

  Future<PaydaySchedule> schedule(ProviderContainer c, DateTime today) async =>
      PaydaySchedule(
        sources: await c.read(incomeSourceRepositoryProvider).watchAll().first,
        entries: await c.read(periodIncomeRepositoryProvider).watchAll().first,
        pay: await c.read(transactionRepositoryProvider).watchPay().first,
        answers: await c.read(paydayAnswerRepositoryProvider).watchAll().first,
        startDay: 3,
        today: today,
      );

  test('the saved file has data in every table', () async {
    final rows = await readFile(file, version: 6);
    for (final table in tablesOf(6)) {
      expect(rows[table], isNotEmpty, reason: table);
    }
    expect(rows['transactions']!.map((t) => t['type']), contains('income'));
    expect(
      rows['transactions']!.where((t) => t['income_source_id'] != null),
      isEmpty,
      reason: 'no version of the app ever linked one',
    );
    expect(
      await tableNames(file, version: 6),
      isNot(contains('payday_answers')),
    );
  });

  test('the upgrade keeps every value of every row', () async {
    final before = await readFile(file, version: 6);

    await session(file, (db, _) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    expect(await readFile(file, version: current), withPaydays(before));
  });

  test('every number and account is what the old app showed, also on the '
      'next start', () async {
    final held = amountsIn(await readFile(file, version: 6));
    for (var start = 0; start < 2; start++) {
      await session(file, (_, c) async {
        expect(await numbers(c), expectedNumbers);
        expect(await amounts(c), held);
      });
    }
  });

  test('nothing asks about a payday, not even a year later', () async {
    await session(file, (_, c) async {
      for (final today in [
        DateTime.utc(2026, 11, 20),
        DateTime.utc(2027, 11, 20),
      ]) {
        expect((await schedule(c, today)).waiting(), isEmpty);
      }
    });
  });

  test('a payday set after the upgrade asks only from that day on, and '
      'changes no month', () async {
    await session(file, (_, c) async {
      final s = (await c.read(incomeSourceRepositoryProvider).watchAll().first)
          .singleWhere((s) => !s.archived);
      expect(s.paydays, Paydays.none);
      await c
          .read(incomeActionsProvider)
          .edit(
            s.id,
            name: s.name,
            paydays: const Paydays.once(15),
            accountId: null,
          );
      expect(await numbers(c), expectedNumbers);
      expect(
        [
          for (final p in (await schedule(
            c,
            DateTime.utc(2026, 12, 20),
          )).waiting())
            (p.source.name, p.date, p.expected),
        ],
        // Paid per day, and December has no workdays yet.
        [('Internship', DateTime.utc(2026, 12, 15), null)],
      );
    });
  });

  test('a stray link to a source is cleared, so that income keeps '
      'counting', () async {
    final executor = NativeDatabase(file);
    await executor.ensureOpen(const AsIs(6));
    await executor.runCustom(
      'UPDATE transactions SET income_source_id = '
      "(SELECT id FROM income_sources LIMIT 1) WHERE type = 'income'",
      const [],
    );
    await executor.close();

    await session(file, (_, c) async {
      expect(await numbers(c), expectedNumbers);
    });
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await readFile(file, version: 6);
    final dying = DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    // The steps had run, and none of them is left.
    expect(dying.columns, isNotNull);
    expect(
      await tableNames(file, version: 6),
      isNot(contains('payday_answers')),
    );
    expect(await readFile(file, version: 6), before);

    await session(file, (db, _) => db.customSelect('SELECT 1').get());
    expect(await readFile(file, version: current), withPaydays(before));
  });

  test('a backup made by the old app restores to exactly what the upgrade '
      'gives', () async {
    final text = fixtureText(6, 'backup_v6.json');
    final c = newPhone();

    final picked = c.read(restoreBackupProvider).check(text);
    await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    final v6 = (jsonDecode(text) as JsonMap)['tables']! as JsonMap;
    final restored = await c.read(backupReaderProvider).readAll();
    expect(restored.schemaVersion, current);
    final tables = restored.toJson()['tables'];
    expect(tables, withPaydaysJson(v6));
    expect(await numbers(c), expectedNumbers);

    final upgraded = await session(
      file,
      (_, c) => c.read(backupReaderProvider).readAll(),
    );
    expect(tables, upgraded.toJson()['tables']);
  });
}
