import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';

import '../../support/screen_numbers.dart';
import 'migration_harness.dart';

/// From a file the schema 1 app wrote to the current version. The step to
/// schema 2 adds the name; the later steps run right after it.
void main() {
  const current = AppDatabase.currentSchemaVersion;
  late File file;

  setUp(() => file = copyOfFixture(1));

  /// [rows] as the current schema should hold them.
  Rows upgraded(Rows rows, {String? name}) => withCostsAsExpenses(
    withoutAccounts(
      withSettings(rows, {'profile_name': name, 'theme_mode': 'system'}),
    ),
  );

  test('the saved file really is schema 1 with data in every table', () async {
    final rows = await readFile(file, version: 1);
    for (final table in tablesOf(1)) {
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
    final before = await readFile(file, version: 1);

    await session(file, (db, _) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    expect(await readFile(file, version: current), upgraded(before));
  });

  test('every number on Budget and Home is what the old app showed', () async {
    final numbers = await session(
      file,
      (_, c) => screenNumbers(c, migrationClock.call),
    );
    expect(
      numbers,
      withMoreTransactions(fixtureText(1, 'screen_numbers_v1.txt')),
    );
  });

  test('a name saved after the upgrade stays, next to the old data', () async {
    final before = await readFile(file, version: 1);

    await session(
      file,
      (_, c) => c.read(settingsRepositoryProvider).setProfileName('Ana'),
    );
    // A second start: nothing to upgrade, and the name is still there.
    final settings = await session(
      file,
      (_, c) => c.read(settingsRepositoryProvider).get(),
    );

    expect(settings.profileName, 'Ana');
    expect(settings.periodStartDay, 3);
    expect(settings.onboardingDone, isTrue);
    final after = await readFile(file, version: current);
    // Saving the name stamps updated_at on that one row. Nothing else.
    final expected = upgraded(before, name: 'Ana');
    expected['app_settings']!.single['updated_at'] =
        after['app_settings']!.single['updated_at'];
    expect(after, expected);
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await readFile(file, version: 1);
    final dying = DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    expect(dying.columns, containsAll(['profile_name', 'theme_mode']));
    // Still a complete schema 1 file, without a half-added column.
    expect(await readFile(file, version: 1), before);

    await session(file, (db, _) => db.customSelect('SELECT 1').get());
    expect(await readFile(file, version: current), upgraded(before));
  });

  test('a backup file made by the old app still restores in full', () async {
    final text = fixtureText(1, 'backup_v1.json');
    final c = newPhone();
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
    expect(restored.schemaVersion, current);
    expect(restored.toJson()['tables'], {
      ...withCostsAsExpensesJson(withoutAccountsJson(v1)),
      'app_settings': [
        {...settings, 'profile_name': null, 'theme_mode': 'system'},
      ],
    });
    expect(
      await screenNumbers(c, migrationClock.call),
      withMoreTransactions(fixtureText(1, 'screen_numbers_v1.txt')),
    );
  });

  test('a new backup carries the name to the other phone', () async {
    final document = await session(file, (_, c) async {
      await c.read(settingsRepositoryProvider).setProfileName('Ana');
      return c.read(backupReaderProvider).readAll();
    });
    final c = newPhone();

    final picked = c
        .read(restoreBackupProvider)
        .check(jsonEncode(document.toJson()));
    await c
        .read(restoreBackupProvider)
        .restore((picked as RestorePicked).document);

    expect((await c.read(settingsRepositoryProvider).get()).profileName, 'Ana');
  });
}
