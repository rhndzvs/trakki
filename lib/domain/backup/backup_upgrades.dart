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
  static const Map<int, BackupUpgradeStep> schemaSteps = {
    1: _schema1To2,
    2: _schema2To3,
    3: _schema3To4,
    4: _schema4To5,
  };

  /// Schema 2 added `app_settings.profile_name`. Older files have no name.
  static JsonMap _schema1To2(JsonMap raw) =>
      _withSetting(raw, 2, 'profile_name', null);

  /// Schema 3 added `app_settings.theme_mode`. Older files follow the phone,
  /// as the app did then.
  static JsonMap _schema2To3(JsonMap raw) =>
      _withSetting(raw, 3, 'theme_mode', 'system');

  /// Schema 4 added accounts. Older files have none, and their transactions
  /// move no account.
  static JsonMap _schema3To4(JsonMap raw) {
    final upgraded = _withColumn(
      raw,
      4,
      BackupTables.transactions,
      'account_id',
      null,
    );
    return _withEmptyTables(upgraded, 4, const [
      BackupTables.accounts,
      BackupTables.accountCorrections,
    ]);
  }

  /// Schema 5 added transfers. Older files have none.
  static JsonMap _schema4To5(JsonMap raw) =>
      _withEmptyTables(raw, 5, const [BackupTables.transfers]);

  /// [raw] as schema [version], with new [names] tables that hold no rows.
  static JsonMap _withEmptyTables(
    JsonMap raw,
    int version,
    List<String> names,
  ) {
    final tables = raw['tables'];
    return {
      ...raw,
      'schemaVersion': version,
      if (tables is JsonMap)
        'tables': {
          ...tables,
          for (final name in names) name: const <Object?>[],
        },
    };
  }

  /// [raw] as schema [version], with [column] added to the settings row.
  static JsonMap _withSetting(
    JsonMap raw,
    int version,
    String column,
    Object? value,
  ) => _withColumn(raw, version, BackupTables.settings, column, value);

  /// [raw] as schema [version], with [column] added to every row of [table].
  /// Anything malformed is passed on as it is, for the parser to refuse.
  static JsonMap _withColumn(
    JsonMap raw,
    int version,
    String table,
    String column,
    Object? value,
  ) {
    final tables = raw['tables'];
    final rows = tables is JsonMap ? tables[table] : null;
    return {
      ...raw,
      'schemaVersion': version,
      if (tables is JsonMap && rows is List<Object?>)
        'tables': {
          ...tables,
          table: [
            for (final row in rows)
              row is JsonMap ? {...row, column: value} : row,
          ],
        },
    };
  }

  /// Keyed by the format version the step upgrades from. Empty while only
  /// format 1 exists.
  static const Map<int, BackupUpgradeStep> formatSteps = {};
}
