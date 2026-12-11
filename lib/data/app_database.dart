import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../domain/plan/category.dart';
import '../domain/plan/income_mode.dart';
import 'converters/date_only_converter.dart';
import 'plan/tables/plan_tables.dart';
import 'tables/app_state_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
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
  /// tables next to the old ones. 4: a fresh start with only app_state and
  /// the Stage 1 tables (the internship-only data was development test
  /// data, see PRD.md). From 4 on, each version's schema is saved in
  /// drift_schemas/ so migrations can be tested.
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 4) {
        // Fresh start: drop every table versions 1 to 3 could hold,
        // app_state included (so the intro shows again), then create the
        // current schema. One transaction, so a failure leaves the old
        // database as it was.
        await transaction(() async {
          for (final table in _beforeVersion4) {
            await customStatement('DROP TABLE IF EXISTS "$table"');
          }
          await m.createAll();
        });
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Every table a version 1 to 3 database can hold, children before the
/// tables they refer to.
const _beforeVersion4 = [
  'plan_entries',
  'month_categories',
  'plan_months',
  'categories',
  'plans',
  'entries',
  'months',
  'settings',
  'app_state',
];
