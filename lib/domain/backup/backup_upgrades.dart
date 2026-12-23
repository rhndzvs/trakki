import 'backup_document.dart';

/// Turns a raw backup (the decoded JSON) of one version into the next, so
/// a file made by an older app still restores.
typedef BackupUpgradeStep = JsonMap Function(JsonMap raw);

/// Upgrade steps for older backup files (ARCHITECTURE.md, Backup and
/// restore).
///
/// The parser runs the steps on the raw JSON before it checks any row, one
/// version at a time, up to the versions this app knows. So the row checks
/// only ever see the current layout.
///
/// Every schema bump must add a step here: `schemaSteps[n]` turns the tables
/// of schema `n` into schema `n + 1` (for example, fill a new column with
/// its default) and sets `schemaVersion` to `n + 1`. A test fails when a
/// version below `AppDatabase.schemaVersion` has no step. Format steps work
/// the same way for changes to the file's own layout.
abstract final class BackupUpgrades {
  /// Keyed by the schema version the step upgrades from.
  static const Map<int, BackupUpgradeStep> schemaSteps = {1: _schema1To2};

  /// Schema 2 added `app_settings.profile_name`. Older files have no name.
  /// Anything malformed is passed on as it is, for the parser to refuse.
  static JsonMap _schema1To2(JsonMap raw) {
    final tables = raw['tables'];
    final settings = tables is JsonMap ? tables[BackupTables.settings] : null;
    return {
      ...raw,
      'schemaVersion': 2,
      if (tables is JsonMap && settings is List<Object?>)
        'tables': {
          ...tables,
          BackupTables.settings: [
            for (final row in settings)
              row is JsonMap ? {...row, 'profile_name': null} : row,
          ],
        },
    };
  }

  /// Keyed by the format version the step upgrades from. Empty while only
  /// format 1 exists.
  static const Map<int, BackupUpgradeStep> formatSteps = {};
}
