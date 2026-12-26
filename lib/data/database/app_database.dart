import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/account_corrections_table.dart';
import 'tables/accounts_table.dart';
import 'tables/allocations_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/categories_table.dart';
import 'tables/income_sources_table.dart';
import 'tables/period_budgets_table.dart';
import 'tables/period_income_table.dart';
import 'tables/transactions_table.dart';
import 'tables/transfers_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppSettingsTable,
    IncomeSourcesTable,
    PeriodIncomeTable,
    CategoriesTable,
    PeriodBudgetsTable,
    AllocationsTable,
    AccountsTable,
    AccountCorrectionsTable,
    TransactionsTable,
    TransfersTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Takes any executor so tests can pass an in-memory database.
  AppDatabase(super.executor);

  /// The on-device database file.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'trakki'));

  /// Also written into backups, and used to refuse a backup made by a
  /// newer schema.
  static const int currentSchemaVersion = 5;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from > to) {
        // An older app on a newer database. Refuse, and change nothing.
        throw UnsupportedError('Database version $from is newer than $to');
      }
      // Drift saves the version only after this returns. Saving it here, in
      // the same transaction as the steps, means an update cut short (a dead
      // battery) leaves a clean old version, never a half-done one that
      // would fail to upgrade again.
      await transaction(() async {
        if (from < 2) {
          await m.addColumn(appSettingsTable, appSettingsTable.profileName);
        }
        if (from < 3) {
          await m.addColumn(appSettingsTable, appSettingsTable.themeMode);
        }
        if (from < 4) {
          await m.createTable(accountsTable);
          await m.createTable(accountCorrectionsTable);
          // Null for every old transaction, so none of them moves an
          // account.
          await m.addColumn(transactionsTable, transactionsTable.accountId);
        }
        if (from < 5) {
          await m.createTable(transfersTable);
        }
        await customStatement('PRAGMA user_version = $to');
      });
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
