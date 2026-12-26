import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../domain/backup/backup_document.dart';
import '../../domain/backup/backup_store.dart';
import '../database/app_database.dart';

/// Replaces every row with a backup's rows (ARCHITECTURE.md, Backup and
/// restore).
///
/// **The one hard delete in the app.** Everything else soft deletes. A
/// restore must leave no old row behind, soft-deleted ones included: a
/// leftover could point at an id the backup does not have, and keeping old
/// rows would make the restore a merge.
///
/// All of it runs in one database transaction, so a failure anywhere (a
/// constraint, a full disk) rolls back to the data from before.
class BackupRestorer implements BackupWriter {
  BackupRestorer(this._db, {@visibleForTesting this.beforeInsert});

  final AppDatabase _db;

  /// Called before each row is inserted, with its table and index. Tests
  /// throw from it to prove a failure halfway leaves the old data intact.
  final void Function(String table, int index)? beforeInsert;

  @override
  Future<void> replaceAll(BackupDocument d) => _db.transaction(() async {
    // Children first, so no foreign key ever points at a deleted row.
    for (final table in <TableInfo<Table, Object?>>[
      _db.paydayAnswersTable,
      _db.transfersTable,
      _db.transactionsTable,
      _db.accountCorrectionsTable,
      _db.allocationsTable,
      _db.periodIncomeTable,
      _db.periodBudgetsTable,
      _db.categoriesTable,
      _db.incomeSourcesTable,
      _db.accountsTable,
      _db.appSettingsTable,
    ]) {
      await _db.delete(table).go();
    }

    // Parents first. One batch per table, so earlier tables are really
    // written before a later one can fail.
    final s = d.settings;
    await _insert(_db.appSettingsTable, BackupTables.settings, [
      AppSettingsTableCompanion.insert(
        id: s.id,
        createdAt: s.createdAt,
        updatedAt: s.updatedAt,
        currencyCode: Value(s.currencyCode),
        periodStartDay: Value(s.periodStartDay),
        // A restored phone is set up, so the router opens the app.
        onboardingDone: const Value(true),
        profileName: Value(s.profileName),
        themeMode: Value(s.themeMode),
      ),
    ]);
    await _insert(_db.accountsTable, BackupTables.accounts, [
      for (final r in d.accounts)
        AccountsTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          name: r.name,
          iconKey: r.iconKey,
          openingAmountMinor: r.openingAmountMinor,
          archived: Value(r.archived),
        ),
    ]);
    await _insert(_db.incomeSourcesTable, BackupTables.incomeSources, [
      for (final r in d.incomeSources)
        IncomeSourcesTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          name: r.name,
          payModel: r.payModel,
          amountMinor: r.amountMinor,
          archived: Value(r.archived),
          startsInPeriod: r.startsInPeriod,
          endsInPeriod: Value(r.endsInPeriod),
          paydayFirst: Value(r.paydayFirst),
          paydaySecond: Value(r.paydaySecond),
          accountId: Value(r.accountId),
          paydaysFrom: Value(r.paydaysFrom),
        ),
    ]);
    await _insert(_db.periodIncomeTable, BackupTables.periodIncome, [
      for (final r in d.periodIncome)
        PeriodIncomeTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          periodKey: r.periodKey,
          incomeSourceId: r.incomeSourceId,
          amountMinor: r.amountMinor,
          units: Value(r.units),
          paydays: Value(r.paydays),
        ),
    ]);
    await _insert(_db.categoriesTable, BackupTables.categories, [
      for (final r in d.categories)
        CategoriesTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          name: r.name,
          kind: r.kind,
          iconKey: r.iconKey,
          colorKey: r.colorKey,
          sortOrder: r.sortOrder,
          archived: Value(r.archived),
        ),
    ]);
    await _insert(_db.periodBudgetsTable, BackupTables.periodBudgets, [
      for (final r in d.periodBudgets)
        PeriodBudgetsTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          periodKey: r.periodKey,
          addUnallocatedToSavings: Value(r.addUnallocatedToSavings),
        ),
    ]);
    await _insert(_db.allocationsTable, BackupTables.allocations, [
      for (final r in d.allocations)
        AllocationsTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          periodKey: r.periodKey,
          categoryId: r.categoryId,
          mode: r.mode,
          value: r.value,
        ),
    ]);
    await _insert(
      _db.accountCorrectionsTable,
      BackupTables.accountCorrections,
      [
        for (final r in d.accountCorrections)
          AccountCorrectionsTableCompanion.insert(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            accountId: r.accountId,
            amountMinor: r.amountMinor,
            occurredOn: r.occurredOn,
          ),
      ],
    );
    await _insert(_db.transactionsTable, BackupTables.transactions, [
      for (final r in d.transactions)
        TransactionsTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          type: r.type,
          amountMinor: r.amountMinor,
          categoryId: Value(r.categoryId),
          incomeSourceId: Value(r.incomeSourceId),
          payday: Value(r.payday),
          accountId: Value(r.accountId),
          occurredOn: r.occurredOn,
          note: Value(r.note),
        ),
    ]);
    await _insert(_db.transfersTable, BackupTables.transfers, [
      for (final r in d.transfers)
        TransfersTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          fromAccountId: r.fromAccountId,
          toAccountId: r.toAccountId,
          amountMinor: r.amountMinor,
          occurredOn: r.occurredOn,
        ),
    ]);
    await _insert(_db.paydayAnswersTable, BackupTables.paydayAnswers, [
      for (final r in d.paydayAnswers)
        PaydayAnswersTableCompanion.insert(
          id: r.id,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          incomeSourceId: r.incomeSourceId,
          payday: r.payday,
          hiddenOn: Value(r.hiddenOn),
          skipped: Value(r.skipped),
        ),
    ]);
  });

  Future<void> _insert<T extends Table, R>(
    TableInfo<T, R> table,
    String name,
    List<Insertable<R>> rows,
  ) async {
    final hook = beforeInsert;
    if (hook != null) {
      for (var i = 0; i < rows.length; i++) {
        hook(name, i);
        await _db.into(table).insert(rows[i]);
      }
      return;
    }
    await _db.batch((b) => b.insertAll(table, rows));
  }
}
