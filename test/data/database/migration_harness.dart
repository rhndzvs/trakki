import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';

import '../../support/fake_backup_file_service.dart';
import '../test_harness.dart';

/// What the migration tests share. Each one starts from a database file that
/// the app of that schema version wrote (`test/fixtures/v1` to `v6`). Never
/// regenerate those files: they stand for the data on users' phones.

typedef Rows = Map<String, List<Map<String, Object?>>>;

final FakeClock migrationClock = FakeClock(DateTime.utc(2026, 11, 20, 12));

/// Opens a file as it is: no migration, no version change.
class AsIs implements QueryExecutorUser {
  const AsIs(this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Future<void> beforeOpen(QueryExecutor e, OpeningDetails d) async {}
}

/// Fails when the upgrade is about to save the new version: the columns are
/// already added, the last moment the phone could die.
class DiesBeforeVersion extends AppDatabase {
  DiesBeforeVersion(super.executor) : super(clock: migrationClock.call);

  /// The settings columns at that moment.
  Set<Object?>? columns;

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) async {
    if (statement.startsWith('PRAGMA user_version =')) {
      final found = await customSelect('PRAGMA table_info(app_settings)').get();
      columns = {for (final c in found) c.data['name']};
      throw StateError('battery died');
    }
    return super.customStatement(statement, args);
  }
}

/// A copy of `test/fixtures/v[version]`'s database, deleted after the test.
File copyOfFixture(int version) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final dir = Directory.systemTemp.createTempSync('trakki_migration');
  addTearDown(() => dir.deleteSync(recursive: true));
  return File('test/fixtures/v$version/trakki_v$version.sqlite')
      .copySync('${dir.path}/trakki.sqlite');
}

String fixtureText(int version, String name) =>
    // Git may check text files out with Windows line ends.
    File('test/fixtures/v$version/$name')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');

/// The tables a database of schema [version] has.
List<String> tablesOf(int version) => [
  for (final table in BackupTables.all)
    if (version >= (_addedIn[table] ?? 1)) table,
];

/// The schema version that added each table that is not from version 1.
const Map<String, int> _addedIn = {
  BackupTables.accounts: 4,
  BackupTables.accountCorrections: 4,
  BackupTables.transfers: 5,
  BackupTables.paydayAnswers: 7,
};

/// The columns schema 7 added, all empty on old rows.
const Map<String, List<String>> _paydayColumns = {
  BackupTables.incomeSources: [
    'payday_first',
    'payday_second',
    'account_id',
    'paydays_from',
  ],
  BackupTables.periodIncome: ['paydays'],
  BackupTables.transactions: ['payday'],
};

/// Rows from before schema 7 as the app should hold them now: no paydays, no
/// answers, and no income linked to a source.
Rows withPaydays(Rows rows) => {
  ...rows,
  BackupTables.paydayAnswers: [],
  for (final MapEntry(key: table, value: columns) in _paydayColumns.entries)
    table: [
      for (final row in rows[table]!)
        {
          ...row,
          for (final column in columns) column: null,
          if (table == BackupTables.transactions) 'income_source_id': null,
        },
    ],
};

/// The same for the tables of a backup file.
JsonMap withPaydaysJson(JsonMap tables) => {
  ...tables,
  ...withPaydays({
    for (final table in _paydayColumns.keys)
      table: (tables[table]! as List).cast<JsonMap>(),
  }),
};

/// Rows from before schema 4 as the app should hold them now: no accounts,
/// no transfers, and no transaction in an account.
Rows withoutAccounts(Rows rows) => {
  ...rows,
  for (final table in _addedIn.keys) table: [],
  'transactions': [
    for (final row in rows['transactions']!) {...row, 'account_id': null},
  ],
};

/// The same for the tables of a backup file.
JsonMap withoutAccountsJson(JsonMap tables) => {
  ...tables,
  for (final table in _addedIn.keys) table: <Object?>[],
  'transactions': [
    for (final row in tables['transactions']! as List)
      {...row as JsonMap, 'account_id': null},
  ],
};

/// One month's cost of an old rate × quantity category, and the expense it
/// must become. Written out by hand, so the tests do not repeat the
/// converter's own math.
typedef OldCost = ({
  String category,
  String period,
  int amount,
  String date,
  String note,
});

/// The only cost in the version 1 to 4 fixtures.
const List<OldCost> commuteCost = [
  (
    category: 'Commute',
    period: '2026-11',
    amount: 200000,
    date: '2026-11-03',
    note: '8 onsite days × 250.00',
  ),
];

/// The expenses [costs] must become. Each takes its id and times from its
/// allocation.
List<Map<String, Object?>> _expensesFor(
  List<Map<String, Object?>> categories,
  List<Map<String, Object?>> allocations,
  List<OldCost> costs,
) => [
  for (final cost in costs)
    () {
      final category = categories.singleWhere(
        (c) => c['name'] == cost.category && c['deleted_at'] == null,
      );
      final allocation = allocations.singleWhere(
        (a) =>
            a['category_id'] == category['id'] &&
            a['period_key'] == cost.period &&
            a['deleted_at'] == null,
      );
      return {
        'id': allocation['id'],
        'created_at': allocation['updated_at'],
        'updated_at': allocation['updated_at'],
        'type': 'expense',
        'amount_minor': cost.amount,
        'category_id': category['id'],
        'income_source_id': null,
        'occurred_on': cost.date,
        'note': cost.note,
        'account_id': null,
      };
    }(),
];

List<Map<String, Object?>> _asSpending(List<Map<String, Object?>> rows) => [
  for (final row in rows)
    {...row, if (row['kind'] == 'rate_quantity') 'kind': 'spending'},
];

/// Rows from before schema 6 as the app should hold them now: the old kind
/// is Spending, and each cost is one more expense. Everything else, the old
/// rates and quantities included, is as it was.
Rows withCostsAsExpenses(Rows rows, [List<OldCost> costs = commuteCost]) =>
    withPaydays({
      ...rows,
      'categories': _asSpending(rows['categories']!),
      'transactions': [
        ...rows['transactions']!,
        for (final e in _expensesFor(
          rows['categories']!,
          rows['allocations']!,
          costs,
        ))
          {...e, 'deleted_at': null},
      ]..sort((a, b) => (a['id']! as String).compareTo(b['id']! as String)),
    });

/// The same for the tables of a backup file, which also lose the rate and
/// quantity fields.
JsonMap withCostsAsExpensesJson(
  JsonMap tables, [
  List<OldCost> costs = commuteCost,
]) {
  final categories = (tables['categories']! as List).cast<JsonMap>();
  final allocations = (tables['allocations']! as List).cast<JsonMap>();
  String order(JsonMap row) => '${row['created_at']} ${row['id']}';
  return withPaydaysJson({
    ...tables,
    'categories': [
      for (final row in _asSpending(categories))
        {...row}
          ..remove('unit_rate_minor')
          ..remove('unit_label'),
    ],
    'allocations': [
      for (final row in allocations)
        {...row}
          ..remove('units')
          ..remove('unit_rate_minor'),
    ],
    'transactions': [
      ...(tables['transactions']! as List).cast<JsonMap>(),
      ..._expensesFor(categories, allocations, costs),
    ]..sort((a, b) => order(a).compareTo(order(b))),
  });
}

/// [numbers] with only the transaction counts of [added]'s periods raised:
/// the one thing on Budget the converted costs may change.
String withMoreTransactions(
  String numbers, [
  Map<String, int> added = const {'2026-11': 1},
]) => numbers.replaceAllMapped(
  RegExp(r'^(\d{4}-\d{2})( .* tx )(\d+)$', multiLine: true),
  (m) => '${m[1]}${m[2]}${int.parse(m[3]!) + (added[m[1]] ?? 0)}',
);

/// The tables that are really in the file.
Future<Set<Object?>> tableNames(File file, {required int version}) async {
  final executor = NativeDatabase(file);
  await executor.ensureOpen(AsIs(version));
  try {
    final found = await executor.runSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
      [],
    );
    return {for (final t in found) t['name']};
  } finally {
    await executor.close();
  }
}

/// Every column of every row, deleted ones too, straight from the file.
Future<Rows> readFile(File file, {required int version}) async {
  final executor = NativeDatabase(file);
  await executor.ensureOpen(AsIs(version));
  try {
    final found = await executor.runSelect('PRAGMA user_version', []);
    expect(found.single['user_version'], version);
    return {
      for (final table in tablesOf(version))
        table: await executor.runSelect('SELECT * FROM $table ORDER BY id', []),
    };
  } finally {
    await executor.close();
  }
}

/// [rows] with [columns] added to (or changed in) the settings row.
Rows withSettings(Rows rows, Map<String, Object?> columns) => {
  ...rows,
  'app_settings': [
    for (final row in rows['app_settings']!) {...row, ...columns},
  ],
};

/// The app's real providers on [db].
ProviderContainer migrationContainer(AppDatabase db) => ProviderContainer(
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    clockProvider.overrideWithValue(migrationClock.call),
    backupFileServiceProvider.overrideWithValue(FakeBackupFileService()),
  ],
);

/// A new phone: an empty database, closed after the test.
ProviderContainer newPhone() {
  final db = openTestDatabase();
  final c = migrationContainer(db);
  addTearDown(() async {
    c.dispose();
    await db.close();
  });
  return c;
}

/// Opens [file] like an app start, runs [work], and closes it.
Future<T> session<T>(
  File file,
  Future<T> Function(AppDatabase db, ProviderContainer c) work,
) async {
  final db = AppDatabase(NativeDatabase(file), clock: migrationClock.call);
  final c = migrationContainer(db);
  try {
    return await work(db, c);
  } finally {
    c.dispose();
    await db.close();
  }
}
