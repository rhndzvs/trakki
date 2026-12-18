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
  /// Keyed by the schema version the step upgrades from. Empty while only
  /// schema 1 exists.
  static const Map<int, BackupUpgradeStep> schemaSteps = {};

  /// Keyed by the format version the step upgrades from. Empty while only
  /// format 1 exists.
  static const Map<int, BackupUpgradeStep> formatSteps = {};
}
