import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  test('the intro starts unseen and stays seen once marked', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final repo = AppStateRepository(db);

    expect(await repo.watchIntroSeen().first, isFalse);
    await repo.setIntroSeen();
    expect(await repo.watchIntroSeen().first, isTrue);
    // Marking it again is harmless.
    await repo.setIntroSeen();
    expect(await repo.watchIntroSeen().first, isTrue);
  });
  test('dismissed alerts are saved as a set and read back', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final repo = AppStateRepository(db);

    expect(await repo.watchDismissedAlerts().first, isEmpty);
    await repo.setDismissedAlerts({'b', 'a|x'});
    expect(await repo.watchDismissedAlerts().first, {'a|x', 'b'});
    await repo.setDismissedAlerts({'c'});
    expect(await repo.watchDismissedAlerts().first, {'c'});
    await repo.clearDismissedAlerts();
    expect(await repo.watchDismissedAlerts().first, isEmpty);
  });

  test('an unreadable saved value counts as nothing dismissed', () async {
    final db = testDatabase();
    addTearDown(db.close);
    await db.customStatement(
      "INSERT INTO app_state (key, value) VALUES ('dismissed_alerts', '{oops')",
    );
    expect(await AppStateRepository(db).watchDismissedAlerts().first, isEmpty);
  });

  test('a version 1 database gains app_state and keeps its data', () async {
    // The version 1 schema with one saved settings row, as an install from
    // before onboarding would have it.
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute(
              'CREATE TABLE settings (id INTEGER NOT NULL DEFAULT 1, '
              'internship_start TEXT NOT NULL, internship_end TEXT NOT NULL, '
              'commute_rate_per_day INTEGER NOT NULL, '
              'max_monthly_commute_budget INTEGER NOT NULL, '
              'default_daily_rate INTEGER NULL, '
              'default_savings_pct REAL NOT NULL, '
              'default_wants_pct REAL NOT NULL, '
              'default_family_pct REAL NOT NULL, PRIMARY KEY (id))',
            );
            raw.execute(
              "INSERT INTO settings VALUES (1, '2026-11-03', '2027-05-03', "
              '22000, 176000, NULL, 30, 20, 30)',
            );
            raw.userVersion = 1;
          },
        ),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);

    final repo = AppStateRepository(db);
    expect(await repo.watchIntroSeen().first, isFalse);
    await repo.setIntroSeen();
    expect(await repo.watchIntroSeen().first, isTrue);

    final settings = await db.select(db.settingsTable).getSingle();
    expect(settings.commuteRatePerDay, 22000);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
  });
}
