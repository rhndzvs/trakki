import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/app_state_repository.dart';
import '../repositories/entry_repository.dart';
import '../repositories/month_repository.dart';
import '../repositories/settings_repository.dart';
import 'database_provider.dart';

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);
final monthRepositoryProvider = Provider(
  (ref) => MonthRepository(ref.watch(databaseProvider)),
);
final entryRepositoryProvider = Provider(
  (ref) => EntryRepository(ref.watch(databaseProvider)),
);
final appStateRepositoryProvider = Provider(
  (ref) => AppStateRepository(ref.watch(databaseProvider)),
);
