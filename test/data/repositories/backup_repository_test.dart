import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';
import 'package:trakki/data/repositories/backup_repository.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late BackupRepository backups;

  setUp(() async {
    db = testDatabase();
    backups = BackupRepository(db);
    await SettingsRepository(
      db,
    ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000));
    final nov = (await MonthRepository(db).watchAll().first).first;
    await EntryRepository(db).add(
      nov.id,
      Entry(
        category: BudgetCategory.wants,
        date: DateTime(2026, 11, 10),
        note: 'Lunch',
        amount: 15000,
      ),
    );
  });

  tearDown(() => db.close());

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  test('read returns settings, every month and its entries', () async {
    final s = (await backups.read())!;
    expect(s.settings.defaultDailyRate, 50000);
    expect(s.months.length, 7);
    expect(s.months.first.month, 11);
    expect(s.months.first.entries.single.note, 'Lunch');
    expect(s.entryCount, 1);
  });

  test('replaceAll swaps in the backup and nothing else', () async {
    final backup = (await backups.read())!;
    // Change the data after the backup was taken.
    await backups.deleteAll();
    await SettingsRepository(db).save(
      BudgetSettings(
        internshipStart: DateTime.utc(2027, 1, 1),
        internshipEnd: DateTime.utc(2027, 2, 28),
      ),
    );
    expect(await count('months'), 2);

    await backups.replaceAll(backup);
    final restored = (await backups.read())!;
    expect(restored.settings.internshipStart, DateTime.utc(2026, 11, 3));
    expect(restored.months.map((m) => '${m.year}-${m.month}'), [
      for (final m in backup.months) '${m.year}-${m.month}',
    ]);
    expect(restored.months.first.entries.single.amount, 15000);
  });

  test('a backup that fails to write changes nothing', () async {
    final bad = BackupSnapshot(
      settings: BudgetSettings.defaults(),
      months: [
        // The same month twice breaks the unique key halfway through.
        for (var i = 0; i < 2; i++)
          BackupMonth(
            year: 2026,
            month: 11,
            inputs: const MonthInputs(
              dailyRate: 1,
              internshipDays: 1,
              onsiteDays: 0,
              savingsPct: 0,
              wantsPct: 0,
              familyPct: 0,
            ),
            entries: const [],
          ),
      ],
    );
    await expectLater(backups.replaceAll(bad), throwsA(anything));
    expect(await count('months'), 7);
    expect(await count('entries'), 1);
    expect((await backups.read())!.settings.defaultDailyRate, 50000);
  });

  test('deleteAll removes settings, months and entries', () async {
    await backups.deleteAll();
    expect(await count('settings'), 0);
    expect(await count('months'), 0);
    expect(await count('entries'), 0);
    expect(await backups.read(), isNull);
  });

  test('deleteAll marks the intro seen and forgets dismissed alerts', () async {
    final appState = AppStateRepository(db);
    await appState.setDismissedAlerts({'x'});
    expect(await appState.watchIntroSeen().first, isFalse);
    await backups.deleteAll();
    expect(await appState.watchIntroSeen().first, isTrue);
    // A fresh start hides no alerts.
    expect(await appState.watchDismissedAlerts().first, isEmpty);
  });
}
