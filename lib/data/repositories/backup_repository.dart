import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../app_database.dart';
import '../mappers.dart';
import '../validation.dart';
import 'app_state_repository.dart';

/// Reads everything for a backup, restores a backup, and deletes all data.
class BackupRepository {
  BackupRepository(this._db);

  final AppDatabase _db;

  /// Everything stored, or null before setup.
  Future<BackupSnapshot?> read() => _db.transaction(() async {
    final settings = await _db.select(_db.settingsTable).getSingleOrNull();
    if (settings == null) return null;
    final months =
        await (_db.select(_db.monthsTable)..orderBy([
              (m) => OrderingTerm.asc(m.year),
              (m) => OrderingTerm.asc(m.month),
            ]))
            .get();
    final entries =
        await (_db.select(_db.entriesTable)..orderBy([
              (e) => OrderingTerm.asc(e.date),
              (e) => OrderingTerm.asc(e.id),
            ]))
            .get();
    return BackupSnapshot(
      settings: settings.toDomain(),
      months: [
        for (final m in months)
          BackupMonth(
            year: m.year,
            month: m.month,
            inputs: m.toDomain().inputs,
            entries: [
              for (final e in entries.where((e) => e.monthId == m.id))
                e.toDomain(),
            ],
          ),
      ],
    );
  });

  /// Replaces all stored data with [snapshot], in one transaction: if any
  /// part fails, nothing changes.
  Future<void> replaceAll(BackupSnapshot snapshot) {
    if (snapshot.settings.validate().isNotEmpty) {
      throw ArgumentError('Invalid settings in backup');
    }
    for (final m in snapshot.months) {
      checkInputs(m.inputs);
      m.entries.forEach(checkEntry);
    }
    return _db.transaction(() async {
      await _deleteAll();
      await _db
          .into(_db.settingsTable)
          .insert(settingsToCompanion(snapshot.settings));
      for (final m in snapshot.months) {
        final id = await _db
            .into(_db.monthsTable)
            .insert(
              inputsToCompanion(m.inputs)
                  .copyWith(year: Value(m.year), month: Value(m.month)),
            );
        for (final e in m.entries) {
          await _db
              .into(_db.entriesTable)
              .insert(
                EntriesTableCompanion.insert(
                  monthId: id,
                  category: e.category,
                  date: e.date,
                  note: e.note,
                  amount: e.amount,
                ),
              );
        }
      }
    });
  }

  /// Deletes settings, months and entries. The app returns to setup, not to
  /// the intro: someone resetting already knows the app, so the intro is
  /// marked as seen (it can still be replayed from Settings). Dismissed
  /// dashboard alerts are forgotten, so a fresh start hides nothing.
  Future<void> deleteAll() => _db.transaction(() async {
    await _deleteAll();
    final appState = AppStateRepository(_db);
    await appState.setIntroSeen();
    await appState.clearDismissedAlerts();
  });

  Future<void> _deleteAll() async {
    await _db.delete(_db.entriesTable).go();
    await _db.delete(_db.monthsTable).go();
    await _db.delete(_db.settingsTable).go();
  }
}
