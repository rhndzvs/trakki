import '../app_database.dart';
import '../tables/app_state_table.dart';

/// App preferences that are not budget data.
class AppStateRepository {
  AppStateRepository(this._db);

  final AppDatabase _db;

  /// Whether the intro slides have been seen (or skipped) on this device.
  Stream<bool> watchIntroSeen() =>
      (_db.select(_db.appStateTable)
            ..where((r) => r.key.equals(AppStateKeys.introSeen)))
          .watchSingleOrNull()
          .map((row) => row?.value == 'true');

  Future<void> setIntroSeen() => _db
      .into(_db.appStateTable)
      .insertOnConflictUpdate(
        AppStateTableCompanion.insert(
          key: AppStateKeys.introSeen,
          value: 'true',
        ),
      );
}
