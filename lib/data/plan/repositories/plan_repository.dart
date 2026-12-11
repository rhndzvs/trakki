import 'package:drift/drift.dart';

import '../../../domain/plan/plan_domain.dart';
import '../../app_database.dart';
import '../live_rows.dart';
import '../plan_mappers.dart';
import '../write_checks.dart';

/// The one active plan.
abstract interface class PlanRepository {
  /// The live plan, or null before setup.
  Stream<Plan?> watchActive();

  Future<Plan?> getActive();

  /// Saves a new plan and its categories in one transaction. Throws
  /// [ArgumentError] when [draft] is not valid and [StateError] when a live
  /// plan already exists.
  Future<({Plan plan, List<Category> categories})> create(PlanDraft draft);

  /// Saves changed plan fields and returns the stored plan.
  Future<Plan> update(Plan plan);
}

class DriftPlanRepository implements PlanRepository {
  DriftPlanRepository(this._db, {required this.ids, required this.clock});

  final AppDatabase _db;
  final IdGenerator ids;
  final Clock clock;

  SimpleSelectStatement<$PlansTableTable, PlanRow> _live() =>
      (_db.select(_db.plansTable).live()
        ..orderBy([(p) => OrderingTerm.asc(p.createdAt)])
        ..limit(1));

  @override
  Stream<Plan?> watchActive() =>
      _live().watchSingleOrNull().map((row) => row?.toDomain());

  @override
  Future<Plan?> getActive() async =>
      (await _live().getSingleOrNull())?.toDomain();

  @override
  Future<({Plan plan, List<Category> categories})> create(
    PlanDraft draft,
  ) async {
    if (!draft.isValid) {
      throw ArgumentError(
        'Invalid plan draft: ${draft.planProblems} '
        '${draft.categoryProblems} ${draft.listProblems}',
      );
    }
    return _db.transaction(() async {
      if (await getActive() != null) {
        throw StateError('A plan already exists');
      }
      final built = draft.build(ids: ids, clock: clock);
      await _db.into(_db.plansTable).insert(planCompanion(built.plan));
      for (final c in built.categories) {
        await _db.into(_db.categoriesTable).insert(categoryCompanion(c));
      }
      return built;
    });
  }

  @override
  Future<Plan> update(Plan plan) async {
    checkPlan(plan);
    return _db.transaction(() async {
      final stored =
          await (_db.select(_db.plansTable).live()
                ..where((p) => p.id.equals(plan.id)))
              .getSingleOrNull();
      if (stored == null) throw StateError('No live plan ${plan.id}');
      final saved = plan.copyWith(updatedAt: clock.nowMillis);
      await (_db.update(
        _db.plansTable,
      )..where((p) => p.id.equals(plan.id))).write(
        planCompanion(saved).copyWith(createdAt: Value(stored.createdAt)),
      );
      return saved;
    });
  }
}
