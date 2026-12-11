import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../domain/budget_category.dart';
import '../domain/plan/category.dart';
import '../domain/plan/income_mode.dart';
import 'converters/date_only_converter.dart';
import 'plan/tables/plan_tables.dart';
import 'tables/app_state_table.dart';
import 'tables/entries_table.dart';
import 'tables/months_table.dart';
import 'tables/settings_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SettingsTable,
    MonthsTable,
    EntriesTable,
    AppStateTable,
    PlansTable,
    CategoriesTable,
    PlanMonthsTable,
    MonthCategoriesTable,
    PlanEntriesTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Takes any executor, so tests can pass an in-memory database.
  AppDatabase(super.executor);

  /// The on-device database. On web this needs `web/sqlite3.wasm` and
  /// `web/drift_worker.js` (see README).
  AppDatabase.open()
    : super(
        driftDatabase(
          name: 'trakki',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
            onResult: (result) {
              if (kDebugMode && result.missingFeatures.isNotEmpty) {
                debugPrint(
                  'Trakki DB on web: using ${result.chosenImplementation}, '
                  'missing ${result.missingFeatures}',
                );
              }
            },
          ),
        ),
      );

  /// 1: settings, months, entries. 2: adds app_state. 3: adds the Stage 1
  /// tables (plans, categories, plan_months, month_categories,
  /// plan_entries) next to the old ones, which stay as they are.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Installs from before version 2 keep all their data and gain the table.
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(appStateTable);
      if (from < 3) {
        // Only adds tables: every existing row is left alone. One
        // transaction, so a failure never leaves half of them behind.
        await transaction(() async {
          await m.createTable(plansTable);
          await m.createTable(categoriesTable);
          await m.createTable(planMonthsTable);
          await m.createTable(monthCategoriesTable);
          await m.createTable(planEntriesTable);
        });
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
