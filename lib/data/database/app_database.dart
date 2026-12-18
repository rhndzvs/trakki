import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/allocations_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/categories_table.dart';
import 'tables/income_sources_table.dart';
import 'tables/period_budgets_table.dart';
import 'tables/period_income_table.dart';
import 'tables/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppSettingsTable,
    IncomeSourcesTable,
    PeriodIncomeTable,
    CategoriesTable,
    PeriodBudgetsTable,
    AllocationsTable,
    TransactionsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Takes any executor so tests can pass an in-memory database.
  AppDatabase(super.executor);

  /// The on-device database file.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'trakki'));

  /// Also written into backups, and used to refuse a backup made by a
  /// newer schema.
  static const int currentSchemaVersion = 1;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
