import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/clock.dart';
import '../core/utils/date_only.dart';
import '../domain/backup/backup_file_service.dart';
import '../domain/backup/backup_store.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/budget_period.dart';
import '../domain/repositories/account_repository.dart';
import '../domain/repositories/allocation_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/income_source_repository.dart';
import '../domain/repositories/payday_answer_repository.dart';
import '../domain/repositories/period_budget_repository.dart';
import '../domain/repositories/period_income_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/repositories/transaction_runner.dart';
import '../domain/repositories/transfer_repository.dart';
import '../domain/templates/template_applier.dart';
import '../domain/usecases/account_actions.dart';
import '../domain/usecases/category_actions.dart';
import '../domain/usecases/change_start_day.dart';
import '../domain/usecases/create_backup.dart';
import '../domain/usecases/export_transactions_csv.dart';
import '../domain/usecases/finish_onboarding.dart';
import '../domain/usecases/income_actions.dart';
import '../domain/usecases/payday_actions.dart';
import '../domain/usecases/prepare_period.dart';
import '../domain/usecases/restore_backup.dart';
import '../domain/usecases/save_allocation.dart';
import '../domain/usecases/transaction_actions.dart';
import '../domain/usecases/transfer_actions.dart';
import 'backup/backup_exporter.dart';
import 'backup/backup_restorer.dart';
import 'backup/platform_backup_file_service.dart';
import 'database/app_database.dart';
import 'drift_transaction_runner.dart';
import 'repositories/local_account_repository.dart';
import 'repositories/local_allocation_repository.dart';
import 'repositories/local_category_repository.dart';
import 'repositories/local_income_source_repository.dart';
import 'repositories/local_payday_answer_repository.dart';
import 'repositories/local_period_budget_repository.dart';
import 'repositories/local_period_income_repository.dart';
import 'repositories/local_settings_repository.dart';
import 'repositories/local_transaction_repository.dart';
import 'repositories/local_transfer_repository.dart';
import 'seed/local_template_applier.dart';

// Lives in data/ because it builds the Drift database. Screens only use the
// repository providers, which are typed to the domain interfaces.

/// Tests override this with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final clockProvider = Provider<Clock>((ref) => systemClock);

final uuidProvider = Provider<Uuid>((ref) => const Uuid());

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => LocalCategoryRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => LocalTransactionRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => LocalAccountRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final transferRepositoryProvider = Provider<TransferRepository>(
  (ref) => LocalTransferRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final incomeSourceRepositoryProvider = Provider<IncomeSourceRepository>(
  (ref) => LocalIncomeSourceRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final periodIncomeRepositoryProvider = Provider<PeriodIncomeRepository>(
  (ref) => LocalPeriodIncomeRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final paydayAnswerRepositoryProvider = Provider<PaydayAnswerRepository>(
  (ref) => LocalPaydayAnswerRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final periodBudgetRepositoryProvider = Provider<PeriodBudgetRepository>(
  (ref) => LocalPeriodBudgetRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final allocationRepositoryProvider = Provider<AllocationRepository>(
  (ref) => LocalAllocationRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

/// Must share the database with the repositories it uses, so their writes
/// join its single transaction.
final templateApplierProvider = Provider<TemplateApplier>(
  (ref) => LocalTemplateApplier(
    ref.watch(appDatabaseProvider),
    categories: ref.watch(categoryRepositoryProvider),
    allocations: ref.watch(allocationRepositoryProvider),
  ),
);

/// Same database as the repositories, so their writes join one transaction.
final transactionRunnerProvider = Provider<TransactionRunner>(
  (ref) => DriftTransactionRunner(ref.watch(appDatabaseProvider)),
);

final finishOnboardingProvider = Provider<FinishOnboarding>(
  (ref) => FinishOnboarding(
    transactions: ref.watch(transactionRunnerProvider),
    settings: ref.watch(settingsRepositoryProvider),
    templates: ref.watch(templateApplierProvider),
    accounts: ref.watch(accountRepositoryProvider),
    incomeSources: ref.watch(incomeSourceRepositoryProvider),
    periodIncome: ref.watch(periodIncomeRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final preparePeriodProvider = Provider<PreparePeriod>(
  (ref) => PreparePeriod(
    transactions: ref.watch(transactionRunnerProvider),
    settings: ref.watch(settingsRepositoryProvider),
    periodIncome: ref.watch(periodIncomeRepositoryProvider),
    allocations: ref.watch(allocationRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final transactionActionsProvider = Provider<TransactionActions>(
  (ref) => TransactionActions(
    transactions: ref.watch(transactionRunnerProvider),
    repository: ref.watch(transactionRepositoryProvider),
    categories: ref.watch(categoryRepositoryProvider),
    accounts: ref.watch(accountRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final accountActionsProvider = Provider<AccountActions>(
  (ref) => AccountActions(
    transactions: ref.watch(transactionRunnerProvider),
    accounts: ref.watch(accountRepositoryProvider),
    logged: ref.watch(transactionRepositoryProvider),
    transfers: ref.watch(transferRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final transferActionsProvider = Provider<TransferActions>(
  (ref) => TransferActions(
    transactions: ref.watch(transactionRunnerProvider),
    transfers: ref.watch(transferRepositoryProvider),
    accounts: ref.watch(accountRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final categoryActionsProvider = Provider<CategoryActions>(
  (ref) => CategoryActions(
    transactions: ref.watch(transactionRunnerProvider),
    categories: ref.watch(categoryRepositoryProvider),
  ),
);

final incomeActionsProvider = Provider<IncomeActions>(
  (ref) => IncomeActions(
    transactions: ref.watch(transactionRunnerProvider),
    sources: ref.watch(incomeSourceRepositoryProvider),
    periodIncome: ref.watch(periodIncomeRepositoryProvider),
    accounts: ref.watch(accountRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final paydayActionsProvider = Provider<PaydayActions>(
  (ref) => PaydayActions(
    transactions: ref.watch(transactionRunnerProvider),
    logged: ref.watch(transactionRepositoryProvider),
    sources: ref.watch(incomeSourceRepositoryProvider),
    periodIncome: ref.watch(periodIncomeRepositoryProvider),
    answers: ref.watch(paydayAnswerRepositoryProvider),
    accounts: ref.watch(accountRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final changeStartDayProvider = Provider<ChangeStartDay>(
  (ref) => ChangeStartDay(
    transactions: ref.watch(transactionRunnerProvider),
    settings: ref.watch(settingsRepositoryProvider),
    sources: ref.watch(incomeSourceRepositoryProvider),
    periodIncome: ref.watch(periodIncomeRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final saveAllocationProvider = Provider<SaveAllocation>(
  (ref) => SaveAllocation(allocations: ref.watch(allocationRepositoryProvider)),
);

/// The settings, live. The router decides between onboarding and the shell
/// from this, so it reacts the moment onboarding finishes.
final settingsStreamProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Makes sure the period containing today has its income rows. Not
/// auto-disposed, so it runs once per app start, when the shell first opens,
/// and again after a restore ([dataEpochProvider]). Returns the period key.
final currentPeriodReadyProvider = FutureProvider<String>((ref) async {
  ref.watch(dataEpochProvider);
  final settings = await ref.read(settingsRepositoryProvider).get();
  final period = BudgetPeriod.containing(
    DateOnly.today(ref.read(clockProvider)),
    settings.periodStartDay,
  );
  await ref.read(periodIncomeRepositoryProvider).ensurePeriod(period.key);
  return period.key;
});

/// Goes up by one each time all data is replaced (a restore). Providers
/// that are not auto-disposed and hold state built from the data watch it,
/// so they start over instead of showing the old data's choices: the
/// viewed period, the Insights range, and period setup.
final dataEpochProvider = NotifierProvider<DataEpochNotifier, int>(
  DataEpochNotifier.new,
);

class DataEpochNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void dataReplaced() => state++;
}

/// Tests override this with a fake. Screens never use it directly; they go
/// through the backup use cases.
final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const PlatformBackupFileService(),
);

final backupReaderProvider = Provider<BackupReader>(
  (ref) => BackupExporter(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final backupWriterProvider = Provider<BackupWriter>(
  (ref) => BackupRestorer(ref.watch(appDatabaseProvider)),
);

final createBackupProvider = Provider<CreateBackup>(
  (ref) => CreateBackup(
    reader: ref.watch(backupReaderProvider),
    files: ref.watch(backupFileServiceProvider),
    clock: ref.watch(clockProvider),
  ),
);

final exportTransactionsCsvProvider = Provider<ExportTransactionsCsv>(
  (ref) => ExportTransactionsCsv(
    reader: ref.watch(backupReaderProvider),
    files: ref.watch(backupFileServiceProvider),
    clock: ref.watch(clockProvider),
  ),
);

final restoreBackupProvider = Provider<RestoreBackup>(
  (ref) => RestoreBackup(
    files: ref.watch(backupFileServiceProvider),
    writer: ref.watch(backupWriterProvider),
    prepareCurrentPeriod: (key) => ref.read(preparePeriodProvider)(key),
    clock: ref.watch(clockProvider),
    currentSchemaVersion: AppDatabase.currentSchemaVersion,
  ),
);

/// Removes backup and CSV files left in the cache by earlier exports. Not
/// auto-disposed, so it runs once per app start (started by `TrakkiApp`).
/// A failure only means a leftover file stays until next time.
final exportLeftoversCleanupProvider = FutureProvider<void>((ref) async {
  try {
    await ref.read(backupFileServiceProvider).deleteLeftovers();
  } on Object {
    // Nothing the user can do about it, and nothing breaks.
  }
});
