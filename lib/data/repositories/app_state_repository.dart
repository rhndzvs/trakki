import 'dart:convert';

import '../app_database.dart';
import '../tables/app_state_table.dart';

/// App preferences that are not budget data.
class AppStateRepository {
  AppStateRepository(this._db);

  final AppDatabase _db;

  Stream<String?> _watch(String key) =>
      (_db.select(_db.appStateTable)..where((r) => r.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  Future<void> _write(String key, String value) => _db
      .into(_db.appStateTable)
      .insertOnConflictUpdate(
        AppStateTableCompanion.insert(key: key, value: value),
      );

  /// Whether the intro slides have been seen (or skipped) on this device.
  Stream<bool> watchIntroSeen() =>
      _watch(AppStateKeys.introSeen).map((v) => v == 'true');

  Future<void> setIntroSeen() => _write(AppStateKeys.introSeen, 'true');

  /// Keys of dashboard alerts the user closed (see `PlanAlert.key`, keyed by category id).
  Stream<Set<String>> watchDismissedAlerts() =>
      _watch(AppStateKeys.dismissedAlerts).map(_decodeKeys);

  Future<void> setDismissedAlerts(Set<String> keys) =>
      _write(AppStateKeys.dismissedAlerts, jsonEncode(keys.toList()..sort()));

  Future<void> clearDismissedAlerts() => (_db.delete(
    _db.appStateTable,
  )..where((r) => r.key.equals(AppStateKeys.dismissedAlerts))).go();

  /// A missing or unreadable value means nothing was dismissed.
  static Set<String> _decodeKeys(String? value) {
    if (value == null) return {};
    try {
      return {...(jsonDecode(value) as List).cast<String>()};
    } on Object {
      return {};
    }
  }
}
