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
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';

import '../../support/screen_numbers.dart';
import '../test_harness.dart';
import 'migration_harness.dart';

/// From a file the schema 5 app wrote to schema 6, where rate × quantity
/// categories become normal Spending categories and each month's cost becomes
/// one expense. No month may show another number, and no account may move.
void main() {
  const current = AppDatabase.currentSchemaVersion;
  late File file;

  setUp(() => file = copyOfFixture(5));

  /// Every cost in the fixture above zero that is not in the future. Laundry
  /// is archived.
  const costs = <OldCost>[
    (
      category: 'Commute',
      period: '2026-07',
      amount: 54000,
      date: '2026-07-28',
      note: '3 onsite days × 180.00',
    ),
    (
      category: 'Laundry',
      period: '2026-08',
      amount: 5000,
      date: '2026-08-28',
      note: '1 load × 50.00',
    ),
    (
      category: 'Commute',
      period: '2026-10',
      amount: 119700,
      date: '2026-10-28',
      note: '6 onsite days × 199.50',
    ),
    (
      category: 'Laundry',
      period: '2026-10',
      amount: 20000,
      date: '2026-10-28',
      note: '4 loads × 50.00',
    ),
    ...commuteCost,
    (
      category: 'Rides',
      period: '2026-11',
      amount: 7750,
      date: '2026-11-03',
      note: '5 × 15.50',
    ),
  ];

  const keys = ['2026-07', '2026-08', ...seededKeys];

  Future<String> numbers(ProviderContainer c) =>
      screenNumbers(c, migrationClock.call, keys: keys);

  /// What the old app showed, with more transactions, and with July and
  /// August in "All time": they had a cost, but no income or transaction, so
  /// the old app skipped them there.
  String expectedNumbers() {
    var text = withMoreTransactions(fixtureText(5, 'screen_numbers_v5.txt'), {
      '2026-07': 1,
      '2026-08': 1,
      '2026-10': 2,
      '2026-11': 2,
    });
    for (final (before, after) in [
      (
        'spent Money(524450) saved Money(400000) periods 3',
        'spent Money(583450) saved Money(400000) periods 5',
      ),
      (
        'Commute Money(319700) / Money(528000)',
        'Commute Money(373700) / Money(628000)',
      ),
      (
        'Laundry Money(20000) / Money(15000)',
        'Laundry Money(25000) / Money(15000)',
      ),
    ]) {
      expect(before.allMatches(text), hasLength(1), reason: before);
      text = text.replaceFirst(before, after);
    }
    return text;
  }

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

  Map<String, int> amounts(AccountBalances b) => {
    for (final a in b.all) a.account.name: a.amount.minor,
  };

  /// What the fixture's accounts held in the schema 5 app.
  Future<void> expectSameAccounts(ProviderContainer c) async {
    final b = await balances(c);
    expect(amounts(b), {'Cash': 165050, 'GCash': 10000, 'Old bank': 7500});
    expect(b.total, const Money(175050));
    expect(b.change, const Money(-49950));
  }

  test('the saved file has every case', () async {
    final rows = await readFile(file, version: 5);
    for (final table in tablesOf(5)) {
      expect(rows[table], isNotEmpty, reason: table);
    }
    final old = [
      for (final c in rows['categories']!)
        if (c['kind'] == 'rate_quantity') c,
    ];
    expect(old.map((c) => (c['name'], c['archived'])), {
      ('Commute', 0),
      ('Laundry', 1),
      ('Rides', 0),
      ('Tolls', 0),
    });
    final ids = {for (final c in old) c['id']: c['name']};
    Iterable<(Object?, Object?, bool)> where(bool Function(JsonMap a) test) => [
      for (final a in rows['allocations']!)
        if (ids.containsKey(a['category_id']) && test(a))
          (ids[a['category_id']], a['period_key'], a['deleted_at'] != null),
    ];
    expect(where((a) => a['units'] == 0), [('Commute', '2026-09', false)]);
    expect(where((a) => a['units'] == null), [('Rides', '2026-10', false)]);
    expect(where((a) => a['unit_rate_minor'] == null), [
      ('Tolls', '2026-11', false),
    ]);
    expect(where((a) => a['deleted_at'] != null), [('Rides', '2026-09', true)]);
    expect(where((a) => a['period_key'] == '2026-12'), [
      ('Commute', '2026-12', false),
    ]);
  });

  test('the upgrade keeps every row and adds only the expenses', () async {
    final before = await readFile(file, version: 5);

    await session(file, (db, _) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    final after = await readFile(file, version: current);
    expect(after, withCostsAsExpenses(before, costs));
    expect(
      after['transactions'],
      hasLength(before['transactions']!.length + costs.length),
    );
  });

  test('every month and every account is what the old app showed, also on the '
      'next start', () async {
    for (var start = 0; start < 2; start++) {
      await session(file, (_, c) async {
        expect(await numbers(c), expectedNumbers());
        await expectSameAccounts(c);
      });
    }
  });

  test('a deleted category gets no expense, and loses the old kind', () async {
    final executor = NativeDatabase(file);
    await executor.ensureOpen(const AsIs(5));
    await executor.runCustom(
      'UPDATE categories SET deleted_at = updated_at WHERE name = ?',
      ['Rides'],
    );
    await executor.close();
    final before = await readFile(file, version: 5);

    await session(file, (db, _) => db.customSelect('SELECT 1').get());

    expect(
      await readFile(file, version: current),
      withCostsAsExpenses(before, [
        for (final cost in costs)
          if (cost.category != 'Rides') cost,
      ]),
    );
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await readFile(file, version: 5);
    final dying = DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    // The steps had run, and none of them is left.
    expect(dying.columns, isNotNull);
    expect(await readFile(file, version: 5), before);

    await session(file, (db, _) => db.customSelect('SELECT 1').get());
    expect(
      await readFile(file, version: current),
      withCostsAsExpenses(before, costs),
    );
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

  test('a backup made by the old app restores to exactly what the upgrade '
      'gives', () async {
    final text = fixtureText(5, 'backup_v5.json');
    final c = newPhone();

    final picked = c.read(restoreBackupProvider).check(text);
    await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    final v5 = (jsonDecode(text) as JsonMap)['tables']! as JsonMap;
    final restored = await c.read(backupReaderProvider).readAll();
    expect(restored.schemaVersion, current);
    final tables = restored.toJson()['tables'];
    expect(tables, withCostsAsExpensesJson(v5, costs));
    expect(await numbers(c), expectedNumbers());
    await expectSameAccounts(c);

    final upgraded = await session(
      file,
      (_, c) => c.read(backupReaderProvider).readAll(),
    );
    expect(tables, upgraded.toJson()['tables']);
  });

  test('afterwards a commute is logged like any expense, and moves its '
      'account', () async {
    await session(file, (db, c) async {
      final commute = (await db.select(db.categoriesTable).get()).singleWhere(
        (r) => r.name == 'Commute',
      );
      final cash = (await balances(c)).all.first.account;
      expect(cash.name, 'Cash');
      await c
          .read(transactionActionsProvider)
          .add(
            TransactionDraft(
              type: TransactionType.expense,
              amount: const Money(22000),
              occurredOn: DateTime.utc(2026, 11, 20),
              categoryId: commute.id,
              accountId: cash.id,
            ),
          );
      expect((await balances(c)).total, const Money(175050 - 22000));
      expect(
        await numbers(c),
        contains('Commute Money(176000) target null actual Money(222000)'),
      );
    });
  });

  test(
    'afterwards a new month copies the budget, with nothing spent',
    () async {
      // The upgrade itself runs on Nov 20.
      await session(file, (db, _) => db.customSelect('SELECT 1').get());

      final db = AppDatabase(NativeDatabase(file));
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(
            FakeClock(DateTime.utc(2027, 1, 5, 12)).call,
          ),
        ],
      );
      addTearDown(() async {
        c.dispose();
        await db.close();
      });

      final prepared = await c.read(preparePeriodProvider)('2027-01');

      expect(prepared.copiedFrom, '2026-12');
      final copy = (await db.select(db.allocationsTable).get()).singleWhere(
        (a) => a.periodKey == '2027-01',
      );
      expect((copy.mode, copy.value), ('fixed', 176000));
      expect((copy.units, copy.unitRateMinor), (null, null));
      expect(
        await c
            .read(transactionRepositoryProvider)
            .watchInRange(DateTime.utc(2026, 12, 3), DateTime.utc(2027, 2, 2))
            .first,
        isEmpty,
      );
    },
  );
}
