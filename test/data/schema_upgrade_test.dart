import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/domain/plan/income_mode.dart';

const newTables = [
  'plans',
  'categories',
  'plan_months',
  'month_categories',
  'plan_entries',
];

void main() {
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('trakki_schema_');
    file = File('${dir.path}/app.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  AppDatabase open() => AppDatabase(
    DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true),
  );

  Future<List<String>> tables(AppDatabase db) async => [
    for (final row
        in await db
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
            .get())
      row.read<String>('name'),
  ];

  test('schema 2 to 3 adds the plan tables and keeps every old row', () async {
    // A schema 2 phone: internship data, then the new tables taken away.
    var db = open();
    await SettingsRepository(db).save(BudgetSettings.defaults());
    final months = await MonthRepository(db).watchAll().first;
    await EntryRepository(db).add(
      months.first.id,
      Entry(
        category: BudgetCategory.wants,
        date: DateTime(months.first.year, months.first.month, 10),
        note: 'Snacks',
        amount: 12345,
      ),
    );
    await AppStateRepository(db).setIntroSeen();
    for (final t in newTables.reversed) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 2');
    expect(await tables(db), isNot(contains('plans')));
    await db.close();

    // Reopening runs the upgrade.
    db = open();
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);
    expect(await tables(db), containsAll(newTables));

    expect(await SettingsRepository(db).watch().first, isNotNull);
    final after = await MonthRepository(db).watchAll().first;
    expect(after, hasLength(months.length));
    final entries = await EntryRepository(db).watchByMonth().first;
    final kept = entries[months.first.id]!.single;
    expect(kept.note, 'Snacks');
    expect(kept.amount, 12345);
    expect(await AppStateRepository(db).watchIntroSeen().first, isTrue);

    // The new tables are empty and usable.
    expect(await db.select(db.plansTable).get(), isEmpty);
    await db
        .into(db.plansTable)
        .insert(
          PlansTableCompanion.insert(
            id: '00000000-0000-4000-8000-000000000001',
            name: 'Test',
            startDate: DateTime.utc(2026, 11, 3),
            incomeMode: IncomeMode.fixedMonthly,
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    expect(await db.select(db.plansTable).get(), hasLength(1));
    await db.close();
  });

  test('a fresh install gets every table at schema 3', () async {
    final db = open();
    expect(
      await tables(db),
      containsAll([...newTables, 'settings', 'months', 'entries', 'app_state']),
    );
    await db.close();
  });
}
