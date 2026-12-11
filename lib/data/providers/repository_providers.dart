import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../plan/repositories/category_repository.dart';
import '../plan/repositories/plan_backup_repository.dart';
import '../plan/repositories/plan_entry_repository.dart';
import '../plan/repositories/plan_month_repository.dart';
import '../plan/repositories/plan_repository.dart';
import '../plan/repositories/plan_setup_repository.dart';
import '../repositories/app_state_repository.dart';
import 'clock_provider.dart';
import 'database_provider.dart';

final appStateRepositoryProvider = Provider(
  (ref) => AppStateRepository(ref.watch(databaseProvider)),
);

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => DriftPlanRepository(
    ref.watch(databaseProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(
    ref.watch(databaseProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);
final planMonthRepositoryProvider = Provider<PlanMonthRepository>(
  (ref) => DriftPlanMonthRepository(
    ref.watch(databaseProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);
final planEntryRepositoryProvider = Provider<PlanEntryRepository>(
  (ref) => DriftPlanEntryRepository(
    ref.watch(databaseProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);
final planSetupRepositoryProvider = Provider<PlanSetupRepository>(
  (ref) => DriftPlanSetupRepository(
    ref.watch(databaseProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);
final planBackupRepositoryProvider = Provider<PlanBackupRepository>(
  (ref) => DriftPlanBackupRepository(
    ref.watch(databaseProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);
