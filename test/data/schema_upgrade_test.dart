import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/app_state_repository.dart';
import 'package:trakki/domain/plan/income_mode.dart';

import '../generated_migrations/schema.dart';

const schema4Tables = [
  'app_state',
  'plans',
  'categories',
  'plan_months',
  'month_categories',
  'plan_entries',
];

/// What a schema 3 phone holds, each with a row: the internship-only
/// data, the Stage 1 tables beside it, and app_state with the intro seen.
/// Column lists are shortened: the upgrade drops these tables whatever
/// their columns.
const schema3Phone = [
  'CREATE TABLE settings (id INTEGER PRIMARY KEY, internship_start TEXT)',
  "INSERT INTO settings VALUES (1, '2026-11-03')",
  'CREATE TABLE months (id INTEGER PRIMARY KEY, year INTEGER, '
      'month INTEGER)',
  'INSERT INTO months VALUES (1, 2026, 11)',
  'CREATE TABLE entries (id INTEGER PRIMARY KEY, month_id INTEGER '
      'REFERENCES months (id), amount INTEGER)',
  'INSERT INTO entries VALUES (1, 1, 12345)',
  'CREATE TABLE app_state (key TEXT PRIMARY KEY, value TEXT)',
  "INSERT INTO app_state VALUES ('intro_seen', 'true')",
  "INSERT INTO app_state VALUES ('dismissed_alerts', '[\"2026-11|x\"]')",
  'CREATE TABLE plans (id TEXT PRIMARY KEY, name TEXT)',
  "INSERT INTO plans VALUES ('p', 'Old')",
  'CREATE TABLE categories (id TEXT PRIMARY KEY, plan_id TEXT '
      'REFERENCES plans (id))',
  "INSERT INTO categories VALUES ('c', 'p')",
  'CREATE TABLE plan_months (id TEXT PRIMARY KEY, plan_id TEXT '
      'REFERENCES plans (id))',
  'CREATE TABLE month_categories (id TEXT PRIMARY KEY, month_id TEXT '
      'REFERENCES plan_months (id))',
  'CREATE TABLE plan_entries (id TEXT PRIMARY KEY, month_id TEXT '
      'REFERENCES plan_months (id))',
];

/// A schema 1 phone: only the internship tables, no app_state.
const schema1Phone = [
  'CREATE TABLE settings (id INTEGER PRIMARY KEY)',
  'INSERT INTO settings VALUES (1)',
  'CREATE TABLE months (id INTEGER PRIMARY KEY)',
  'CREATE TABLE entries (id INTEGER PRIMARY KEY)',
];

void main() {
  /// A database that ran [statements] at [version] before Trakki opens it.
  AppDatabase open(List<String> statements, int version) => AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(
        setup: (raw) {
          for (final sql in statements) {
            raw.execute(sql);
          }
          raw.userVersion = version;
        },
      ),
      closeStreamsSynchronously: true,
    ),
  );

  Future<List<String>> tables(AppDatabase db) async => [
    for (final row
        in await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' "
              "AND name NOT LIKE 'sqlite_%'",
            )
            .get())
      row.read<String>('name'),
  ];

  Future<int> userVersion(AppDatabase db) async =>
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      );

  test('schema 4 matches the saved snapshot in drift_schemas/', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final db = AppDatabase(await verifier.startAt(4));
    addTearDown(db.close);
    await verifier.migrateAndValidate(
      db,
      4,
      options: const ValidationOptions(validateDropped: true),
    );
  });

  test('schema 3 to 4 is a fresh start: every old table and row is gone, '
      'and the intro shows again', () async {
    final db = open(schema3Phone, 3);
    addTearDown(db.close);

    expect(await userVersion(db), 4);
    expect(await tables(db), unorderedEquals(schema4Tables));
    await db.validateDatabaseSchema(
      options: const ValidationOptions(validateDropped: true),
    );
    expect(await db.select(db.appStateTable).get(), isEmpty);
    expect(await db.select(db.plansTable).get(), isEmpty);
    final appState = AppStateRepository(db);
    expect(await appState.watchIntroSeen().first, isFalse);
    expect(await appState.watchDismissedAlerts().first, isEmpty);

    // The new tables are usable, and app_state keeps its keys.
    await appState.setIntroSeen();
    expect(await appState.watchIntroSeen().first, isTrue);
    await db
        .into(db.plansTable)
        .insert(
          PlansTableCompanion.insert(
            id: '00000000-0000-4000-8000-000000000001',
            name: 'Internship',
            startDate: DateTime.utc(2026, 11, 3),
            incomeMode: IncomeMode.dailyRate,
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    expect(await db.select(db.plansTable).get(), hasLength(1));
  });

  test('schema 1 to 4 is a fresh start too', () async {
    final db = open(schema1Phone, 1);
    addTearDown(db.close);
    expect(await userVersion(db), 4);
    expect(await tables(db), unorderedEquals(schema4Tables));
    await db.validateDatabaseSchema(
      options: const ValidationOptions(validateDropped: true),
    );
  });

  test('a fresh install gets only the schema 4 tables', () async {
    final db = open(const [], 0);
    addTearDown(db.close);
    expect(await userVersion(db), 4);
    expect(await tables(db), unorderedEquals(schema4Tables));
  });
}
