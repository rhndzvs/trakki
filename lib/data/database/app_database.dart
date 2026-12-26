import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/utils/clock.dart';
import '../../core/utils/date_only.dart';
import '../../domain/backup/unit_cost_conversion.dart';
import 'tables/account_corrections_table.dart';
import 'tables/accounts_table.dart';
import 'tables/allocations_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/categories_table.dart';
import 'tables/income_sources_table.dart';
import 'tables/payday_answers_table.dart';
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
    PaydayAnswersTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Takes any executor so tests can pass an in-memory database.
  /// The clock gives the migration to schema 6 today's date.
  AppDatabase(super.executor, {this._clock = systemClock});

  /// The on-device database file.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'trakki'));

  final Clock _clock;

  /// Also written into backups, and used to refuse a backup made by a
  /// newer schema.
  static const int currentSchemaVersion = 7;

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
        if (from < 6) {
          await _unitCostsToExpenses();
        }
        if (from < 7) {
          await m.addColumn(incomeSourcesTable, incomeSourcesTable.paydayFirst);
          await m.addColumn(
            incomeSourcesTable,
            incomeSourcesTable.paydaySecond,
          );
          await m.addColumn(incomeSourcesTable, incomeSourcesTable.accountId);
          await m.addColumn(incomeSourcesTable, incomeSourcesTable.paydaysFrom);
          await m.addColumn(periodIncomeTable, periodIncomeTable.paydays);
          await m.addColumn(transactionsTable, transactionsTable.payday);
          await m.createIndex(transactionsSourcePaydayLive);
          await m.createTable(paydayAnswersTable);
          await m.createIndex(paydayAnswersSourcePaydayLive);
          // From now on a source means received pay, which Budget leaves out.
          // The app never set one before, but a stray one must keep counting.
          await customStatement(
            'UPDATE transactions SET income_source_id = NULL '
            'WHERE income_source_id IS NOT NULL',
          );
        }
        await customStatement('PRAGMA user_version = $to');
      });
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Schema 6: rate × quantity categories become Spending categories, and
  /// each month's cost becomes one expense with no account (see
  /// [UnitCostConversion]). Plain SQL, so later changes to the table classes
  /// cannot change what this step does. The old rates and quantities stay in
  /// their columns, unused.
  Future<void> _unitCostsToExpenses() async {
    final settings = await customSelect(
      'SELECT period_start_day FROM app_settings '
      'WHERE deleted_at IS NULL ORDER BY created_at, id LIMIT 1',
    ).getSingleOrNull();
    final startDay = settings?.read<int>('period_start_day') ?? 1;
    final today = DateOnly.today(_clock);

    final costs = await customSelect(
      'SELECT a.id, a.updated_at, a.period_key, a.category_id, a.units, '
      'a.unit_rate_minor, c.unit_label '
      'FROM allocations a JOIN categories c ON c.id = a.category_id '
      'WHERE c.kind = ? AND a.deleted_at IS NULL AND c.deleted_at IS NULL '
      'ORDER BY a.period_key, a.id',
      variables: [const Variable<String>(UnitCostConversion.oldKind)],
    ).get();
    for (final row in costs) {
      final expense = UnitCostConversion.expenseFor(
        periodKey: row.read<String>('period_key'),
        units: row.readNullable<int>('units'),
        rateMinor: row.readNullable<int>('unit_rate_minor'),
        unitLabel: row.readNullable<String>('unit_label'),
        startDay: startDay,
        today: today,
      );
      if (expense == null) {
        continue;
      }
      await customStatement(
        'INSERT INTO transactions (id, created_at, updated_at, type, '
        'amount_minor, category_id, occurred_on, note) '
        "VALUES (?, ?, ?, 'expense', ?, ?, ?, ?)",
        [
          row.data['id'],
          row.data['updated_at'],
          row.data['updated_at'],
          expense.amountMinor,
          row.data['category_id'],
          expense.occurredOn,
          expense.note,
        ],
      );
    }

    // Deleted ones too, so the app never meets the old kind again.
    await customStatement(
      "UPDATE categories SET kind = 'spending' WHERE kind = ?",
      [UnitCostConversion.oldKind],
    );
  }
}
