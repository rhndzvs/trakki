import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../domain/category.dart';
import 'converters.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [SettingsTable, MonthsTable, EntriesTable])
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

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
