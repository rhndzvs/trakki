import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/clock.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import 'database/app_database.dart';
import 'repositories/local_category_repository.dart';
import 'repositories/local_settings_repository.dart';
import 'repositories/local_transaction_repository.dart';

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
