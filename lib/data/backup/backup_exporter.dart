import 'package:drift/drift.dart';

import '../../core/constants/app_info.dart';
import '../../core/utils/clock.dart';
import '../../domain/backup/backup_document.dart';
import '../../domain/backup/backup_store.dart';
import '../database/app_database.dart';
import '../database/tables/base_columns.dart';

/// Reads every live row into a [BackupDocument] (ARCHITECTURE.md, Backup
/// and restore). One database transaction, so the file is one consistent
/// snapshot even if a write lands while it is being read. Holds rows only,
/// never calculated totals.
class BackupExporter implements BackupReader {
  BackupExporter(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  /// Live rows of [table], oldest first, so the file is stable.
  Future<List<R>> _live<T extends Table, R>(TableInfo<T, R> table) {
    final query = _db.select(table)
      ..where((t) => (t as BaseColumns).deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc((t as BaseColumns).createdAt),
        (t) => OrderingTerm.asc((t as BaseColumns).id),
      ]);
    return query.get();
  }

  @override
  Future<BackupDocument> readAll() => _db.transaction(() async {
    final settings = await _live(_db.appSettingsTable);
    if (settings.isEmpty) {
      // The settings row is made on the app's first read, long before any
      // screen can ask for a backup.
      throw StateError('No settings row to back up');
    }
    final s = settings.first;
    return BackupDocument(
      formatVersion: BackupFormat.formatVersion,
      schemaVersion: AppDatabase.currentSchemaVersion,
      appVersion: AppInfo.version,
      exportedAt: _clock().toUtc(),
      settings: BackupSettings(
        id: s.id,
        createdAt: s.createdAt,
        updatedAt: s.updatedAt,
        currencyCode: s.currencyCode,
        periodStartDay: s.periodStartDay,
        onboardingDone: s.onboardingDone,
        profileName: s.profileName,
        themeMode: s.themeMode,
      ),
      incomeSources: [
        for (final r in await _live(_db.incomeSourcesTable))
          BackupIncomeSource(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            name: r.name,
            payModel: r.payModel,
            amountMinor: r.amountMinor,
            archived: r.archived,
            startsInPeriod: r.startsInPeriod,
            endsInPeriod: r.endsInPeriod,
            paydayFirst: r.paydayFirst,
            paydaySecond: r.paydaySecond,
            accountId: r.accountId,
            paydaysFrom: r.paydaysFrom,
          ),
      ],
      periodIncome: [
        for (final r in await _live(_db.periodIncomeTable))
          BackupPeriodIncome(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            periodKey: r.periodKey,
            incomeSourceId: r.incomeSourceId,
            amountMinor: r.amountMinor,
            units: r.units,
            paydays: r.paydays,
          ),
      ],
      categories: [
        for (final r in await _live(_db.categoriesTable))
          BackupCategory(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            name: r.name,
            kind: r.kind,
            iconKey: r.iconKey,
            colorKey: r.colorKey,
            sortOrder: r.sortOrder,
            archived: r.archived,
          ),
      ],
      periodBudgets: [
        for (final r in await _live(_db.periodBudgetsTable))
          BackupPeriodBudget(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            periodKey: r.periodKey,
            addUnallocatedToSavings: r.addUnallocatedToSavings,
          ),
      ],
      allocations: [
        for (final r in await _live(_db.allocationsTable))
          BackupAllocation(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            periodKey: r.periodKey,
            categoryId: r.categoryId,
            mode: r.mode,
            value: r.value,
          ),
      ],
      accounts: [
        for (final r in await _live(_db.accountsTable))
          BackupAccount(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            name: r.name,
            iconKey: r.iconKey,
            openingAmountMinor: r.openingAmountMinor,
            archived: r.archived,
          ),
      ],
      accountCorrections: [
        for (final r in await _live(_db.accountCorrectionsTable))
          BackupAccountCorrection(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            accountId: r.accountId,
            amountMinor: r.amountMinor,
            occurredOn: r.occurredOn,
          ),
      ],
      transactions: [
        for (final r in await _live(_db.transactionsTable))
          BackupTransaction(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            type: r.type,
            amountMinor: r.amountMinor,
            occurredOn: r.occurredOn,
            categoryId: r.categoryId,
            incomeSourceId: r.incomeSourceId,
            payday: r.payday,
            accountId: r.accountId,
            note: r.note,
          ),
      ],
      transfers: [
        for (final r in await _live(_db.transfersTable))
          BackupTransfer(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            fromAccountId: r.fromAccountId,
            toAccountId: r.toAccountId,
            amountMinor: r.amountMinor,
            occurredOn: r.occurredOn,
          ),
      ],
      paydayAnswers: [
        for (final r in await _live(_db.paydayAnswersTable))
          BackupPaydayAnswer(
            id: r.id,
            createdAt: r.createdAt,
            updatedAt: r.updatedAt,
            incomeSourceId: r.incomeSourceId,
            payday: r.payday,
            hiddenOn: r.hiddenOn,
            skipped: r.skipped,
          ),
      ],
    );
  });
}
