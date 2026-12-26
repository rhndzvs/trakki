import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/backup/backup_parser.dart';
import 'package:trakki/domain/backup/transactions_csv.dart';
import 'package:trakki/domain/calculators/budget_calculator.dart';
import 'package:trakki/domain/calculators/period_categories.dart';

import '../test_harness.dart';

/// Every row gets the same timestamps, and rows of a table share their
/// sort values (sort order, name, period key, date), so only the id can
/// decide the order.
const String _sameTime = '2026-11-03T09:00:00.000Z';
const int _rounds = 50;
const int _perTable = 4;
const List<String> _keys = ['2026-10', '2026-11'];

/// A random v4-looking UUID from [random], so a failing round can be
/// replayed from its seed.
String _uuid(Random random) {
  final hex = List.generate(32, (_) => random.nextInt(16).toRadixString(16));
  final s = hex.join();
  return '${s.substring(0, 8)}-${s.substring(8, 12)}-4${s.substring(13, 16)}-'
      'a${s.substring(17, 20)}-${s.substring(20)}';
}

JsonMap _base(String id) => {
  'id': id,
  'created_at': _sameTime,
  'updated_at': _sameTime,
};

/// A valid backup file whose rows all tie on everything but their id. Each
/// table's rows are shuffled, so the insertion order is random as well.
String _tiedFile(Random random) {
  List<String> ids() => [for (var i = 0; i < _perTable; i++) _uuid(random)];
  final sources = ids();
  final categories = ids();
  final transactions = ids();
  final accounts = ids();
  List<JsonMap> shuffled(List<JsonMap> rows) => rows..shuffle(random);

  return jsonEncode({
    'format': 'trakki-backup',
    'formatVersion': 1,
    'schemaVersion': AppDatabase.currentSchemaVersion,
    'appVersion': '1.0.0+1',
    'exportedAt': '2026-11-20T12:00:00.000Z',
    'tables': {
      'app_settings': [
        {
          ..._base(_uuid(random)),
          'currency_code': 'PHP',
          'period_start_day': 1,
          'onboarding_done': true,
          'profile_name': null,
          'theme_mode': 'system',
        },
      ],
      'income_sources': shuffled([
        for (final id in sources)
          {
            ..._base(id),
            'name': 'Same',
            'pay_model': 'fixed',
            'amount_minor': 100000,
            'archived': false,
            'starts_in_period': '2026-10',
            'ends_in_period': null,
            'payday_first': 15,
            'payday_second': 30,
            'account_id': accounts.first,
            'paydays_from': '2026-10-01',
          },
      ]),
      'period_income': shuffled([
        for (final key in _keys)
          for (final source in sources)
            {
              ..._base(_uuid(random)),
              'period_key': key,
              'income_source_id': source,
              'amount_minor': 100000,
              'units': null,
              'paydays': 2,
            },
      ]),
      'categories': shuffled([
        for (final (i, id) in categories.indexed)
          {
            ..._base(id),
            'name': 'Same',
            // Two savings categories tie for the leftover bonus too.
            'kind': i.isEven ? 'savings' : 'spending',
            'icon_key': 'wallet',
            'color_key': 'pink',
            'unit_rate_minor': null,
            'unit_label': null,
            'sort_order': 0,
            'archived': false,
          },
      ]),
      'period_budgets': shuffled([
        for (final key in _keys)
          {
            ..._base(_uuid(random)),
            'period_key': key,
            'add_unallocated_to_savings': true,
          },
      ]),
      'allocations': shuffled([
        for (final key in _keys)
          for (final category in categories)
            {
              ..._base(_uuid(random)),
              'period_key': key,
              'category_id': category,
              'mode': 'percent',
              'value': 1000,
              'units': null,
              'unit_rate_minor': null,
            },
      ]),
      'transactions': shuffled([
        for (final (i, id) in transactions.indexed)
          {
            ..._base(id),
            'type': 'expense',
            'amount_minor': 25000,
            'category_id': categories[i],
            'income_source_id': null,
            'occurred_on': '2026-11-05',
            'note': 'Same',
            // Savings deposits have no account.
            'account_id': i.isEven ? null : accounts[i],
            'payday': null,
          },
        // Received pay, one per source for the same payday.
        for (final source in sources)
          {
            ..._base(_uuid(random)),
            'type': 'income',
            'amount_minor': 200000,
            'category_id': null,
            'income_source_id': source,
            'occurred_on': '2026-11-05',
            'note': 'Same',
            'account_id': accounts.first,
            'payday': '2026-10-15',
          },
      ]),
      'payday_answers': shuffled([
        for (final source in sources)
          {
            ..._base(_uuid(random)),
            'income_source_id': source,
            'payday': '2026-11-15',
            'hidden_on': '2026-11-20',
            'skipped': false,
          },
      ]),
      'accounts': shuffled([
        for (final id in accounts)
          {
            ..._base(id),
            'name': 'Same',
            'icon_key': 'wallet',
            'opening_amount_minor': 1000,
            'archived': false,
          },
      ]),
      'account_corrections': shuffled([
        for (final id in accounts)
          {
            ..._base(_uuid(random)),
            'account_id': id,
            'amount_minor': 1,
            'occurred_on': '2026-11-05',
          },
      ]),
      'transfers': shuffled([
        for (final (i, id) in accounts.indexed)
          {
            ..._base(_uuid(random)),
            'from_account_id': id,
            'to_account_id': accounts[(i + 1) % accounts.length],
            'amount_minor': 1,
            'occurred_on': '2026-11-05',
          },
      ]),
    },
  });
}

/// One in-memory database with the app's repositories.
class _Db {
  _Db() : db = openTestDatabase() {
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 20, 12)),
      ],
    );
  }

  final AppDatabase db;
  late final ProviderContainer c;

  T read<T>(ProviderListenable<T> provider) => c.read(provider);

  Future<void> close() async {
    c.dispose();
    await db.close();
  }

  /// Every list the app reads, as ids in the order they come back.
  Future<Map<String, List<String>>> lists() async {
    List<String> idsOf(Iterable<Object> rows) => [
      for (final r in rows) (r as dynamic).id as String,
    ];
    final categories = await read(categoryRepositoryProvider).watchAll().first;
    final allocations = await read(allocationRepositoryProvider)
        .watchForPeriod('2026-11')
        .first;
    final transactions = await read(transactionRepositoryProvider)
        .watchInRange(DateTime.utc(2026), DateTime.utc(2026, 12, 31))
        .first;
    final doc = await read(backupReaderProvider).readAll();
    return {
      'sources.watchAll': idsOf(
        await read(incomeSourceRepositoryProvider).watchAll().first,
      ),
      'sources.watchActive': idsOf(
        await read(incomeSourceRepositoryProvider).watchActive().first,
      ),
      'categories.watchAll': idsOf(categories),
      'categories.watchActive': idsOf(
        await read(categoryRepositoryProvider).watchActive().first,
      ),
      'allocations.watchForPeriod': idsOf(allocations),
      'allocations.watchInKeyRange': idsOf(
        await read(allocationRepositoryProvider)
            .watchInKeyRange('2026-01', '2026-12')
            .first,
      ),
      'periodIncome.watchForPeriod': idsOf(
        await read(periodIncomeRepositoryProvider)
            .watchForPeriod('2026-11')
            .first,
      ),
      'periodIncome.watchInKeyRange': idsOf(
        await read(periodIncomeRepositoryProvider)
            .watchInKeyRange('2026-01', '2026-12')
            .first,
      ),
      'periodBudgets.watchInKeyRange': idsOf(
        await read(periodBudgetRepositoryProvider)
            .watchInKeyRange('2026-01', '2026-12')
            .first,
      ),
      'transactions.watchInRange': idsOf(transactions),
      'PeriodCategories.forPeriod': idsOf(
        PeriodCategories.forPeriod(
          all: categories,
          periodKey: '2026-11',
          allocations: allocations,
          transactions: transactions,
        ),
      ),
      'bonusSavingsCategory': [
        BudgetCalculator.bonusSavingsCategory(categories)!.id,
      ],
      'accounts.watchAll': idsOf(
        await read(accountRepositoryProvider).watchAll().first,
      ),
      'accounts.watchCorrections': idsOf(
        await read(accountRepositoryProvider).watchCorrections().first,
      ),
      'transactions.watchWithAccount': idsOf(
        await read(transactionRepositoryProvider).watchWithAccount().first,
      ),
      'transactions.watchPay': idsOf(
        await read(transactionRepositoryProvider).watchPay().first,
      ),
      'periodIncome.watchAll': idsOf(
        await read(periodIncomeRepositoryProvider).watchAll().first,
      ),
      'paydayAnswers.watchAll': idsOf(
        await read(paydayAnswerRepositoryProvider).watchAll().first,
      ),
      'transfers.watchAll': idsOf(
        await read(transferRepositoryProvider).watchAll().first,
      ),
      'csv': [
        TransactionsCsv.build(
          doc.transactions,
          doc.transfers,
          doc.categories,
          doc.accounts,
          doc.incomeSources,
        ),
      ],
      'export': [jsonEncode(doc.toJson()['tables'])],
    };
  }
}

void main() {
  test(
    'every list keeps its order through a backup and restore, for '
    '$_rounds sets of random ids with tied timestamps and sort values',
    () async {
      for (var seed = 0; seed < _rounds; seed++) {
        final random = Random(seed);
        final file = BackupParser.parse(
          _tiedFile(random),
          currentSchemaVersion: AppDatabase.currentSchemaVersion,
          today: DateTime.utc(2026, 11, 20),
        );
        expect(file, isA<BackupValid>(), reason: 'seed $seed: $file');

        // The original phone: rows inserted in a random order.
        final original = _Db();
        await original
            .read(backupWriterProvider)
            .replaceAll((file as BackupValid).document);
        final before = await original.lists();
        final backup = await original.read(backupReaderProvider).readAll();
        await original.close();

        // The new phone, restored from the original's backup.
        final restored = _Db();
        await restored.read(backupWriterProvider).replaceAll(backup);
        final after = await restored.lists();
        await restored.close();

        for (final name in before.keys) {
          expect(after[name], before[name], reason: 'seed $seed: $name');
        }
        // The tie always goes to the id, whatever the insertion order.
        List<String> sorted(List<String> ids) => [...ids]..sort();
        for (final name in [
          'sources.watchAll',
          'categories.watchAll',
          'allocations.watchForPeriod',
          'periodIncome.watchForPeriod',
          'PeriodCategories.forPeriod',
          'accounts.watchAll',
          'accounts.watchCorrections',
        ]) {
          expect(
            before[name],
            sorted(before[name]!),
            reason: 'seed $seed: $name',
          );
        }
        for (final name in [
          'transactions.watchInRange',
          'transfers.watchAll',
        ]) {
          expect(
            before[name],
            sorted(before[name]!).reversed,
            reason: 'seed $seed: $name, newest first, so ids descend on a tie',
          );
        }
      }
    },
  );
}
