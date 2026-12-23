import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';

import '../../support/fake_backup_file_service.dart';
import '../../support/screen_numbers.dart';
import '../test_harness.dart';

// Written by the schema 1 app itself, before schema 2 existed. Never
// regenerate them: they stand for the data on users' phones.
const String _fixtures = 'test/fixtures/v1';

typedef _Rows = Map<String, List<Map<String, Object?>>>;

/// Opens a file as it is: no migration, no version change.
class _AsIs implements QueryExecutorUser {
  const _AsIs(this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Future<void> beforeOpen(QueryExecutor e, OpeningDetails d) async {}
}

/// Every column of every row, deleted ones too, straight from the file.
Future<_Rows> _readFile(File file, {required int version}) async {
  final executor = NativeDatabase(file);
  await executor.ensureOpen(_AsIs(version));
  try {
    final found = await executor.runSelect('PRAGMA user_version', []);
    expect(found.single['user_version'], version);
    return {
      for (final table in BackupTables.all)
        table: await executor.runSelect('SELECT * FROM $table ORDER BY id', []),
    };
  } finally {
    await executor.close();
  }
}

/// [rows] as schema 2 should hold them: the same, plus a name.
_Rows _withName(_Rows rows, String? name) => {
  ...rows,
  'app_settings': [
    for (final row in rows['app_settings']!) {...row, 'profile_name': name},
  ],
};

/// Fails when the upgrade is about to save the new version: the column is
/// already added, the last moment the phone could die.
class _DiesBeforeVersion extends AppDatabase {
  _DiesBeforeVersion(super.executor);

  /// Whether the new column was there at that moment.
  bool? columnWasAdded;

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) async {
    if (statement.startsWith('PRAGMA user_version =')) {
      final columns = await customSelect(
        'PRAGMA table_info(app_settings)',
      ).get();
      columnWasAdded = columns.any((c) => c.data['name'] == 'profile_name');
      throw StateError('battery died');
    }
    return super.customStatement(statement, args);
  }
}

String _fixtureText(String name) =>
    // Git may check text files out with Windows line ends.
    File('$_fixtures/$name').readAsStringSync().replaceAll('\r\n', '\n');

void main() {
  final clock = FakeClock(DateTime.utc(2026, 11, 20, 12));
  late File file;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = Directory.systemTemp.createTempSync('trakki_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    file = File('$_fixtures/trakki_v1.sqlite')
        .copySync('${dir.path}/trakki.sqlite');
  });

  /// The app's real providers on [db].
  ProviderContainer container(AppDatabase db) => ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock.call),
      backupFileServiceProvider.overrideWithValue(FakeBackupFileService()),
    ],
  );

  /// Opens the file like an app start, runs [work], and closes it.
  Future<T> session<T>(
    Future<T> Function(AppDatabase db, ProviderContainer c) work,
  ) async {
    final db = AppDatabase(NativeDatabase(file));
    final c = container(db);
    try {
      return await work(db, c);
    } finally {
      c.dispose();
      await db.close();
    }
  }

  test('the saved file really is schema 1 with data in every table', () async {
    final rows = await _readFile(file, version: 1);
    for (final table in BackupTables.all) {
      expect(rows[table], isNotEmpty, reason: table);
    }
    expect(rows['app_settings']!.single, isNot(contains('profile_name')));
    expect(
      rows['transactions']!.where((r) => r['deleted_at'] != null),
      hasLength(1),
    );
    expect(rows['categories']!.where((r) => r['archived'] == 1), hasLength(1));
  });

  test('the upgrade keeps every value of every row', () async {
    final before = await _readFile(file, version: 1);

    await session((db, _) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    expect(await _readFile(file, version: 2), _withName(before, null));
  });

  test('every number on Budget and Home is what the old app showed', () async {
    final numbers = await session((_, c) => screenNumbers(c, clock.call));
    expect(numbers, _fixtureText('screen_numbers_v1.txt'));
  });

  test('a name saved after the upgrade stays, next to the old data', () async {
    final before = await _readFile(file, version: 1);

    await session(
      (_, c) => c.read(settingsRepositoryProvider).setProfileName('Ana'),
    );
    // A second start: nothing to upgrade, and the name is still there.
    final settings = await session(
      (_, c) => c.read(settingsRepositoryProvider).get(),
    );

    expect(settings.profileName, 'Ana');
    expect(settings.periodStartDay, 3);
    expect(settings.onboardingDone, isTrue);
    final after = await _readFile(file, version: 2);
    // Saving the name stamps updated_at on that one row. Nothing else.
    final expected = _withName(before, 'Ana');
    expected['app_settings']!.single['updated_at'] =
        after['app_settings']!.single['updated_at'];
    expect(after, expected);
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await _readFile(file, version: 1);
    final dying = _DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    expect(dying.columnWasAdded, isTrue);
    // Still a complete schema 1 file, without a half-added column.
    expect(await _readFile(file, version: 1), before);

    await session((db, _) => db.customSelect('SELECT 1').get());
    expect(await _readFile(file, version: 2), _withName(before, null));
  });

  test('an app older than the file refuses it and changes nothing', () async {
    final newer = NativeDatabase(file);
    await newer.ensureOpen(const _AsIs(3));
    await newer.close();
    final before = await _readFile(file, version: 3);

    final db = AppDatabase(NativeDatabase(file));
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(isA<UnsupportedError>()),
    );
    await db.close();

    expect(await _readFile(file, version: 3), before);
  });

  test('a backup file made by the old app still restores in full', () async {
    final text = _fixtureText('backup_v1.json');
    final db = openTestDatabase();
    final c = container(db);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    // The phone already has a name. A restore replaces everything.
    await c.read(settingsRepositoryProvider).setProfileName('Old phone');

    final picked = c.read(restoreBackupProvider).check(text);
    expect(picked, isA<RestorePicked>());
    final done = await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);
    expect(done.periodPrepared, isTrue);

    final v1 = (jsonDecode(text) as JsonMap)['tables']! as JsonMap;
    final settings = (v1['app_settings']! as List).single as JsonMap;
    final restored = await c.read(backupReaderProvider).readAll();
    expect(restored.schemaVersion, 2);
    expect(restored.toJson()['tables'], {
      ...v1,
      'app_settings': [
        {...settings, 'profile_name': null},
      ],
    });
    expect(
      await screenNumbers(c, clock.call),
      _fixtureText('screen_numbers_v1.txt'),
    );
  });

  test('a new backup carries the name to the other phone', () async {
    final document = await session((_, c) async {
      await c.read(settingsRepositoryProvider).setProfileName('Ana');
      return c.read(backupReaderProvider).readAll();
    });
    final db = openTestDatabase();
    final c = container(db);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });

    final picked = c
        .read(restoreBackupProvider)
        .check(jsonEncode(document.toJson()));
    await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    expect(
      (await c.read(settingsRepositoryProvider).get()).profileName,
      'Ana',
    );
  });
}
