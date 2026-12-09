import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../app_database.dart';
import '../mappers.dart';
import '../validation.dart';

class MonthRepository {
  MonthRepository(this._db);

  final AppDatabase _db;

  /// All stored months, oldest first.
  Stream<List<MonthRecord>> watchAll() =>
      (_db.select(_db.monthsTable)..orderBy([
            (m) => OrderingTerm.asc(m.year),
            (m) => OrderingTerm.asc(m.month),
          ]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  Future<void> updateInputs(int monthId, MonthInputs inputs) async {
    checkInputs(inputs);
    await (_db.update(
      _db.monthsTable,
    )..where((m) => m.id.equals(monthId))).write(inputsToCompanion(inputs));
  }

  /// Deletes a month and its entries. Only for an explicit user action.
  Future<void> delete(int monthId) =>
      (_db.delete(_db.monthsTable)..where((m) => m.id.equals(monthId))).go();
}
