import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/backup/backup_document.dart';
import 'package:trakki/domain/models/app_theme_mode.dart';
import 'package:trakki/domain/usecases/restore_backup.dart';

import '../../support/screen_numbers.dart';
import 'migration_harness.dart';

/// From a file the schema 2 app wrote to schema 3, which adds the Appearance
/// choice. Everyone starts on System, which is what the app did before.
void main() {
  const current = AppDatabase.currentSchemaVersion;
  late File file;

  setUp(() => file = copyOfFixture(2));

  Rows upgraded(Rows rows) => withCostsAsExpenses(
    withoutAccounts(withSettings(rows, {'theme_mode': 'system'})),
  );

  test('the saved file really is schema 2 with data in every table', () async {
    final rows = await readFile(file, version: 2);
    for (final table in tablesOf(2)) {
      expect(rows[table], isNotEmpty, reason: table);
    }
    final settings = rows['app_settings']!.single;
    expect(settings['profile_name'], 'Ana');
    expect(settings, isNot(contains('theme_mode')));
  });

  test('the upgrade keeps every value of every row', () async {
    final before = await readFile(file, version: 2);

    final settings = await session(file, (db, c) async {
      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      expect(integrity.single.data.values.single, 'ok');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
      return c.read(settingsRepositoryProvider).get();
    });

    expect(settings.themeMode, AppThemeMode.system);
    expect(await readFile(file, version: current), upgraded(before));
  });

  test('every number on Budget and Home is what the old app showed', () async {
    final numbers = await session(
      file,
      (_, c) => screenNumbers(c, migrationClock.call),
    );
    expect(
      numbers,
      withMoreTransactions(fixtureText(2, 'screen_numbers_v2.txt')),
    );
  });

  test('a choice saved after the upgrade is there on the next start', () async {
    await session(
      file,
      (_, c) => c
          .read(settingsRepositoryProvider)
          .update(themeMode: AppThemeMode.dark),
    );
    final settings = await session(
      file,
      (_, c) => c.read(settingsRepositoryProvider).get(),
    );
    expect(settings.themeMode, AppThemeMode.dark);
    expect(settings.profileName, 'Ana');
  });

  test('an update cut short leaves the old file, and works later', () async {
    final before = await readFile(file, version: 2);
    final dying = DiesBeforeVersion(NativeDatabase(file));

    await expectLater(
      dying.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>()),
    );
    await dying.close();

    expect(dying.columns, contains('theme_mode'));
    expect(await readFile(file, version: 2), before);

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

  test(
    'a backup file made by the old app restores in full, as System',
    () async {
      final text = fixtureText(2, 'backup_v2.json');
      final c = newPhone();
      // The phone is on Dark. A restore replaces everything.
      await c
          .read(settingsRepositoryProvider)
          .update(themeMode: AppThemeMode.dark);

      final picked = c.read(restoreBackupProvider).check(text);
      await c
          .read(restoreBackupProvider)
          .restore((picked as RestorePicked).document);

      final v2 = (jsonDecode(text) as JsonMap)['tables']! as JsonMap;
      final settings = (v2['app_settings']! as List).single as JsonMap;
      final restored = await c.read(backupReaderProvider).readAll();
      expect(restored.schemaVersion, current);
      expect(restored.toJson()['tables'], {
        ...withCostsAsExpensesJson(withoutAccountsJson(v2)),
        'app_settings': [
          {...settings, 'theme_mode': 'system'},
        ],
      });
      expect(
        await screenNumbers(c, migrationClock.call),
        withMoreTransactions(fixtureText(2, 'screen_numbers_v2.txt')),
      );
    },
  );
}
