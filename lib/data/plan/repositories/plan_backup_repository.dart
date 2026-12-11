import '../../../domain/plan/plan_domain.dart';
import '../../app_database.dart';
import '../backup/snapshot_validation.dart';
import '../live_rows.dart';
import '../plan_mappers.dart';
import '../../repositories/app_state_repository.dart';
import 'plan_month_repository.dart';

/// Reads every live Stage 1 record for a backup, and replaces them all from
/// one.
abstract interface class PlanBackupRepository {
  /// Every live record, or null before setup.
  Future<PlanSnapshot?> read();

  /// Replaces all Stage 1 data with [snapshot] in one transaction: if any
  /// part fails, nothing changes. Throws [ArgumentError] for an invalid
  /// snapshot.
  Future<void> replaceAll(PlanSnapshot snapshot);

  /// "Reset all data": deletes every plan record for good, the one hard
  /// delete. The app returns to setup, not to the intro: someone resetting
  /// already knows the app, so the intro is marked as seen (it can still be
  /// replayed from Settings). Dismissed alerts are forgotten, so a fresh
  /// start hides nothing.
  Future<void> deleteAll();
}

class DriftPlanBackupRepository implements PlanBackupRepository {
  DriftPlanBackupRepository(this._db, {required this.ids, required this.clock});

  final AppDatabase _db;
  final IdGenerator ids;
  final Clock clock;

  @override
  Future<PlanSnapshot?> read() => _db.transaction(() async {
    final planRow = await (_db.select(_db.plansTable).live()..limit(1))
        .getSingleOrNull();
    if (planRow == null) return null;
    final plan = planRow.toDomain();
    final categories =
        await (_db.select(_db.categoriesTable).live()
              ..where((c) => c.planId.equals(plan.id)))
            .get();
    final months = await DriftPlanMonthRepository(
      _db,
      ids: ids,
      clock: clock,
    ).getAll(plan.id);
    final monthIds = {for (final m in months) m.id};
    final entries = await _db.select(_db.planEntriesTable).live().get();
    return PlanSnapshot(
      plan: plan,
      categories: [for (final c in categories) c.toDomain()]
        ..sort((a, b) => a.position.compareTo(b.position)),
      months: months,
      entries: [
        for (final e in entries)
          if (monthIds.contains(e.monthId)) e.toDomain(),
      ]..sort((a, b) => a.date.compareTo(b.date)),
    );
  });

  @override
  Future<void> replaceAll(PlanSnapshot snapshot) async {
    final problems = validatePlanSnapshot(snapshot);
    if (problems.isNotEmpty) {
      throw ArgumentError('Invalid snapshot: ${problems.first}');
    }
    return _db.transaction(() async {
      await _deletePlanData();

      await _db.into(_db.plansTable).insert(planCompanion(snapshot.plan));
      for (final c in snapshot.categories) {
        await _db.into(_db.categoriesTable).insert(categoryCompanion(c));
      }
      for (final m in snapshot.months) {
        await _db.into(_db.planMonthsTable).insert(monthCompanion(m));
        for (final i in m.inputs) {
          await _db.into(_db.monthCategoriesTable).insert(inputCompanion(i));
        }
      }
      for (final e in snapshot.entries) {
        await _db.into(_db.planEntriesTable).insert(entryCompanion(e));
      }
    });
  }

  @override
  Future<void> deleteAll() => _db.transaction(() async {
    await _deletePlanData();
    final appState = AppStateRepository(_db);
    await appState.setIntroSeen();
    await appState.clearDismissedAlerts();
  });

  /// Children first, so foreign keys hold at every step.
  Future<void> _deletePlanData() async {
    await _db.delete(_db.planEntriesTable).go();
    await _db.delete(_db.monthCategoriesTable).go();
    await _db.delete(_db.planMonthsTable).go();
    await _db.delete(_db.categoriesTable).go();
    await _db.delete(_db.plansTable).go();
  }
}
