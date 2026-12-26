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
/// the app of that schema version wrote (`test/fixtures/v1` to `v4`). Never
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
  DiesBeforeVersion(super.executor);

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
  final db = AppDatabase(NativeDatabase(file));
  final c = migrationContainer(db);
  try {
    return await work(db, c);
  } finally {
    c.dispose();
    await db.close();
  }
}
