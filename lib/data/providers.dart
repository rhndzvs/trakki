import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/clock.dart';
import '../domain/repositories/allocation_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/income_source_repository.dart';
import '../domain/repositories/period_budget_repository.dart';
import '../domain/repositories/period_income_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/templates/template_applier.dart';
import 'database/app_database.dart';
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
