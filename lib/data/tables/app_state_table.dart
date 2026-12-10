import 'package:drift/drift.dart';

/// Small app preferences that are not budget data, such as whether the intro
/// has been seen. One row per key. Not part of backups, and "Reset all data"
/// keeps it.
@DataClassName('AppStateRow')
class AppStateTable extends Table {
  @override
  String get tableName => 'app_state';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Keys used in [AppStateTable].
abstract final class AppStateKeys {
  static const introSeen = 'intro_seen';
  static const dismissedAlerts = 'dismissed_alerts';
}
