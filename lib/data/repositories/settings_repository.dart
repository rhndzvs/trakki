import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../app_database.dart';
import '../mappers.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// The saved settings, or null before setup is completed.
  Stream<BudgetSettings?> watch() => _db
      .select(_db.settingsTable)
      .watchSingleOrNull()
      .map((row) => row?.toDomain());

  Future<BudgetSettings?> get() async =>
      (await _db.select(_db.settingsTable).getSingleOrNull())?.toDomain();

  /// Saves settings and creates any months the internship period now covers.
  /// Existing months, including ones now outside the period, are kept as is.
  Future<void> save(BudgetSettings settings) async {
    final errors = settings.validate();
    if (errors.isNotEmpty) throw ArgumentError('Invalid settings: $errors');

    await _db.transaction(() async {
      await _db
          .into(_db.settingsTable)
          .insertOnConflictUpdate(settingsToCompanion(settings));

      final existing = await _db.select(_db.monthsTable).get();
      final plan = reconcileMonths(
        existingKeys: existing.map((m) => monthKey(m.year, m.month)),
        start: settings.internshipStart,
        end: settings.internshipEnd,
      );
      for (final span in plan.toCreate) {
        final inputs = MonthInputs.defaultsFor(span, settings);
        await _db
            .into(_db.monthsTable)
            .insert(
              inputsToCompanion(inputs)
                  .copyWith(year: Value(span.year), month: Value(span.month)),
            );
      }
    });
  }
}
