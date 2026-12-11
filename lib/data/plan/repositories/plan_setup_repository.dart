import '../../../domain/plan/plan_domain.dart';
import '../../app_database.dart';
import 'category_repository.dart';
import 'plan_month_repository.dart';
import 'plan_repository.dart';

/// Saves a whole plan setup at once: the plan, its categories and the
/// months it covers, so a screen never sees a plan without its months.
abstract interface class PlanSetupRepository {
  /// Creates the plan and its categories from [draft], then every month it
  /// covers on [today], in one transaction. Throws like
  /// [PlanRepository.create].
  Future<Plan> create(PlanDraft draft, {required DateTime today});

  /// Saves the changed [plan] and [categories] (their names, defaults,
  /// rates and caps), then creates any month the plan now covers. Existing
  /// months keep their own values, including months now outside the dates.
  /// One transaction: if any part fails, nothing changes.
  Future<void> save({
    required Plan plan,
    required List<Category> categories,
    required DateTime today,
  });
}

class DriftPlanSetupRepository implements PlanSetupRepository {
  DriftPlanSetupRepository(this._db, {required this.ids, required this.clock});

  final AppDatabase _db;
  final IdGenerator ids;
  final Clock clock;

  late final _plans = DriftPlanRepository(_db, ids: ids, clock: clock);
  late final _categories = DriftCategoryRepository(_db, ids: ids, clock: clock);
  late final _months = DriftPlanMonthRepository(_db, ids: ids, clock: clock);

  @override
  Future<Plan> create(PlanDraft draft, {required DateTime today}) =>
      _db.transaction(() async {
        final built = await _plans.create(draft);
        await _months.ensureMonths(
          plan: built.plan,
          categories: built.categories,
          today: today,
        );
        return built.plan;
      });

  @override
  Future<void> save({
    required Plan plan,
    required List<Category> categories,
    required DateTime today,
  }) => _db.transaction(() async {
    final saved = await _plans.update(plan);
    final stored = {for (final c in await _categories.getAll(plan.id)) c.id: c};
    for (final c in categories) {
      final old = stored[c.id];
      if (old == null) throw StateError('No live category ${c.id}');
      if (old.name != c.name || old.rule != c.rule) {
        await _categories.update(c);
      }
    }
    await _months.ensureMonths(
      plan: saved,
      categories: await _categories.getAll(plan.id),
      today: today,
    );
  });
}
