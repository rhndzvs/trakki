import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/clock.dart';
import '../core/utils/date_only.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/budget_period.dart';
import '../domain/repositories/allocation_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/income_source_repository.dart';
import '../domain/repositories/period_budget_repository.dart';
import '../domain/repositories/period_income_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/repositories/transaction_runner.dart';
import '../domain/templates/template_applier.dart';
import '../domain/usecases/category_actions.dart';
import '../domain/usecases/change_start_day.dart';
import '../domain/usecases/finish_onboarding.dart';
import '../domain/usecases/income_actions.dart';
import '../domain/usecases/prepare_period.dart';
import '../domain/usecases/save_allocation.dart';
import '../domain/usecases/transaction_actions.dart';
import 'database/app_database.dart';
import 'drift_transaction_runner.dart';
import 'repositories/local_allocation_repository.dart';
import 'repositories/local_category_repository.dart';
import 'repositories/local_income_source_repository.dart';
import 'repositories/local_period_budget_repository.dart';
import 'repositories/local_period_income_repository.dart';
import 'repositories/local_settings_repository.dart';
import 'repositories/local_transaction_repository.dart';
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
  (ref) => SaveAllocation(
    transactions: ref.watch(transactionRunnerProvider),
    allocations: ref.watch(allocationRepositoryProvider),
  ),
);

/// The settings, live. The router decides between onboarding and the shell
/// from this, so it reacts the moment onboarding finishes.
final settingsStreamProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Makes sure the period containing today has its income rows. Not
/// auto-disposed, so it runs once per app start, when the shell first opens.
/// Returns the period key.
final currentPeriodReadyProvider = FutureProvider<String>((ref) async {
  final settings = await ref.read(settingsRepositoryProvider).get();
  final period = BudgetPeriod.containing(
    DateOnly.today(ref.read(clockProvider)),
    settings.periodStartDay,
  );
  await ref.read(periodIncomeRepositoryProvider).ensurePeriod(period.key);
  return period.key;
});
