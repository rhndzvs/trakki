import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/backup_repository.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/features/settings/providers/backup_providers.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_backup_files.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeBackupFiles files;

  setUp(() {
    db = testDatabase();
    files = FakeBackupFiles();
  });
  tearDown(() => db.close());

  Future<void> addEntry(WidgetTester tester, int amount, String note) =>
      tester.runAsync(() async {
        final nov = (await MonthRepository(db).watchAll().first).first;
        await EntryRepository(db).add(
          nov.id,
          Entry(
            category: BudgetCategory.wants,
            date: DateTime(2026, 11, 10),
            note: note,
            amount: amount,
          ),
        );
      });

  Future<void> openSettingsWithData(WidgetTester tester) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000)),
    );
    await addEntry(tester, 120000, 'Movies');
    await pumpApp(
      tester,
      db,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    await openSettings(tester);
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.text(label);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await settle(tester);
  }

  Future<List<String>> storedNotes(WidgetTester tester) async {
    final s = await tester.runAsync(() => BackupRepository(db).read());
    return [
      for (final m in s!.months)
        for (final e in m.entries) e.note,
    ];
  }

  testWidgets('export, then import restores the exported data', (tester) async {
    await openSettingsWithData(tester);

    await tapButton(tester, 'Export backup');
    expect(files.savedName, startsWith('trakki-backup-'));
    expect(files.savedName, endsWith('.json'));
    expect(find.textContaining('Backup saved as trakki-backup-'), findsOne);

    // Change the data after exporting.
    await addEntry(tester, 50000, 'Concert');
    expect(await storedNotes(tester), unorderedEquals(['Movies', 'Concert']));

    files.toPick = files.savedBytes;
    await tapButton(tester, 'Import backup');
    expect(find.text('Replace all your data?'), findsOneWidget);
    expect(
      find.textContaining(
        'This backup covers Nov 3, 2026 – May 3, 2027 with 7 months and '
        '1 entry.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('your 7 months and 2 entries'), findsOne);

    await tester.tap(find.text('Replace my data'));
    await settle(tester);
    expect(
      find.text('Backup imported. Your data has been restored.'),
      findsOne,
    );
    expect(await storedNotes(tester), ['Movies']);

    // Back on the dashboard, it shows the restored totals.
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('₱1,200.00'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('cancelling the import confirmation keeps current data', (
    tester,
  ) async {
    await openSettingsWithData(tester);
    await tapButton(tester, 'Export backup');
    await addEntry(tester, 50000, 'Concert');

    files.toPick = files.savedBytes;
    await tapButton(tester, 'Import backup');
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Replace all your data?'), findsNothing);
    expect(await storedNotes(tester), unorderedEquals(['Movies', 'Concert']));
    await unmount(tester);
  });

  testWidgets('an invalid file explains the problem and changes nothing', (
    tester,
  ) async {
    await openSettingsWithData(tester);
    files.toPick = utf8.encode('{"format": "trakki-backup", "version": 1}');
    await tapButton(tester, 'Import backup');

    expect(find.text("Can't import this file"), findsOneWidget);
    expect(find.textContaining('This backup is damaged'), findsOneWidget);
    expect(find.text('Replace all your data?'), findsNothing);
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await storedNotes(tester), ['Movies']);
    await unmount(tester);
  });

  testWidgets('a file that is not a backup says so', (tester) async {
    await openSettingsWithData(tester);
    files.toPick = utf8.encode('hello');
    await tapButton(tester, 'Import backup');
    expect(find.textContaining("This file isn't a Trakki backup."), findsOne);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await unmount(tester);
  });

  testWidgets('reset asks first, deletes everything, and opens setup', (
    tester,
  ) async {
    await openSettingsWithData(tester);

    await tapButton(tester, 'Reset all data');
    expect(find.text('Delete all data?'), findsOneWidget);
    expect(find.textContaining('7 months and 1 entry'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(await storedNotes(tester), ['Movies']);

    await tapButton(tester, 'Reset all data');
    await tester.tap(find.text('Delete everything'));
    await settle(tester);
    // Straight to setup: the intro is not shown again after a reset.
    expect(find.text('When is your internship?'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(await tester.runAsync(() => BackupRepository(db).read()), isNull);
    await unmount(tester);
  });
}
