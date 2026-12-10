import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../app_database.dart';
import '../mappers.dart';
import '../validation.dart';

class EntryRepository {
  EntryRepository(this._db);

  final AppDatabase _db;

  /// Every entry, grouped by month id, each list newest first.
  Stream<Map<int, List<Entry>>> watchByMonth() =>
      (_db.select(_db.entriesTable)..orderBy([
            (e) => OrderingTerm.desc(e.date),
            (e) => OrderingTerm.desc(e.id),
          ]))
          .watch()
          .map((rows) {
            final byMonth = <int, List<Entry>>{};
            for (final row in rows) {
              byMonth.putIfAbsent(row.monthId, () => []).add(row.toDomain());
            }
            return byMonth;
          });

  /// Returns the new entry's id.
  Future<int> add(int monthId, Entry entry) {
    checkEntry(entry);
    return _db
        .into(_db.entriesTable)
        .insert(
          EntriesTableCompanion.insert(
            monthId: monthId,
            category: entry.category,
            date: entry.date,
            note: entry.note,
            amount: entry.amount,
          ),
        );
  }

  Future<void> delete(int entryId) =>
      (_db.delete(_db.entriesTable)..where((e) => e.id.equals(entryId))).go();
}
