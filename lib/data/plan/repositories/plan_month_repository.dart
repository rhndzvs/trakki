import 'package:drift/drift.dart';

import '../../../domain/plan/plan_domain.dart';
import '../../app_database.dart';
import '../live_rows.dart';
import '../plan_mappers.dart';
import '../write_checks.dart';

/// A plan's months, each with its live category inputs.
abstract interface class PlanMonthRepository {
  /// Live months of [planId], oldest first.
  Stream<List<PlanMonth>> watchAll(String planId);

  Future<List<PlanMonth>> getAll(String planId);

  /// Creates every month [plan] should have on [today] and doesn't yet,
  /// from the defaults. A month that was soft-deleted is revived with its
  /// old id. Returns the created or revived months.
  Future<List<PlanMonth>> ensureMonths({
    required Plan plan,
    required List<Category> categories,
    required DateTime today,
  });

  /// Saves [month]'s values and its live inputs. Only rows that changed get
  /// a new `updatedAt`.
  Future<PlanMonth> update(PlanMonth month);
}

class DriftPlanMonthRepository implements PlanMonthRepository {
  DriftPlanMonthRepository(this._db, {required this.ids, required this.clock});

  final AppDatabase _db;
  final IdGenerator ids;
  final Clock clock;

  JoinedSelectStatement<HasResultSet, dynamic> _query(String planId) {
    final months = _db.planMonthsTable;
    final inputs = _db.monthCategoriesTable;
    return _db.select(months).join([
        leftOuterJoin(
          inputs,
          inputs.monthId.equalsExp(months.id) & isLive(inputs),
        ),
      ])
      ..where(months.planId.equals(planId) & isLive(months))
      ..orderBy([
        OrderingTerm.asc(months.year),
        OrderingTerm.asc(months.month),
      ]);
  }

  List<PlanMonth> _group(List<TypedResult> rows) {
    final months = <String, PlanMonthRow>{};
    final inputs = <String, List<MonthCategoryInput>>{};
    for (final row in rows) {
      final m = row.readTable(_db.planMonthsTable);
      months[m.id] = m;
      final i = row.readTableOrNull(_db.monthCategoriesTable);
      final list = inputs.putIfAbsent(m.id, () => []);
      if (i != null) list.add(i.toDomain());
    }
    return [for (final m in months.values) m.toDomain(inputs[m.id]!)];
  }

  @override
  Stream<List<PlanMonth>> watchAll(String planId) =>
      _query(planId).watch().map(_group);

  @override
  Future<List<PlanMonth>> getAll(String planId) async =>
      _group(await _query(planId).get());

  @override
  Future<List<PlanMonth>> ensureMonths({
    required Plan plan,
    required List<Category> categories,
    required DateTime today,
  }) => _db.transaction(() async {
    final created = backfillPlanMonths(
      plan: plan,
      existing: await getAll(plan.id),
      categories: categories,
      today: today,
      ids: ids,
      clock: clock,
    );
    return [for (final m in created) await _insertOrRevive(m)];
  });

  /// Inserts [m], or revives the soft-deleted month with the same key and
  /// gives its id to [m]'s inputs.
  Future<PlanMonth> _insertOrRevive(PlanMonth m) async {
    checkMonth(m);
    final t = _db.planMonthsTable;
    final old =
        await (_db.select(t)..where(
              (r) =>
                  r.planId.equals(m.planId) &
                  r.year.equals(m.year) &
                  r.month.equals(m.month),
            ))
            .getSingleOrNull();
    if (old != null && old.deletedAt == null) {
      throw StateError('Month ${m.ref} already exists');
    }
    final id = old?.id ?? m.id;
    final month = PlanMonth(
      id: id,
      planId: m.planId,
      year: m.year,
      month: m.month,
      incomeMode: m.incomeMode,
      monthlyIncome: m.monthlyIncome,
      dailyRate: m.dailyRate,
      workdays: m.workdays,
      createdAt: old?.createdAt ?? m.createdAt,
      updatedAt: m.updatedAt,
      inputs: [
        for (final i in m.inputs)
          MonthCategoryInput(
            id: i.id,
            monthId: id,
            categoryId: i.categoryId,
            pct: i.pct,
            amount: i.amount,
            days: i.days,
            createdAt: i.createdAt,
            updatedAt: i.updatedAt,
          ),
      ],
    );
    await _db.into(t).insertOnConflictUpdate(monthCompanion(month));
    return month.copyWith(
      inputs: [for (final i in month.inputs) await insertOrReviveInput(_db, i)],
    );
  }

  @override
  Future<PlanMonth> update(PlanMonth month) async {
    checkMonth(month);
    return _db.transaction(() async {
      final stored = (await getAll(month.planId))
          .where((m) => m.id == month.id)
          .firstOrNull;
      if (stored == null) throw StateError('No live month ${month.id}');
      final now = clock.nowMillis;

      var saved = stored;
      if (month.incomeMode != stored.incomeMode ||
          month.monthlyIncome != stored.monthlyIncome ||
          month.dailyRate != stored.dailyRate ||
          month.workdays != stored.workdays) {
        saved = stored.copyWith(
          incomeMode: month.incomeMode,
          monthlyIncome: () => month.monthlyIncome,
          dailyRate: () => month.dailyRate,
          workdays: month.workdays,
          updatedAt: now,
        );
        await (_db.update(
          _db.planMonthsTable,
        )..where((m) => m.id.equals(month.id))).write(monthCompanion(saved));
      }

      final inputs = <MonthCategoryInput>[];
      for (final old in stored.inputs) {
        final next = month.inputFor(old.categoryId);
        if (next == null ||
            (next.pct == old.pct &&
                next.amount == old.amount &&
                next.days == old.days)) {
          inputs.add(old);
          continue;
        }
        final changed = old.copyWith(
          pct: () => next.pct,
          amount: () => next.amount,
          days: () => next.days,
          updatedAt: now,
        );
        await (_db.update(
          _db.monthCategoriesTable,
        )..where((i) => i.id.equals(old.id))).write(inputCompanion(changed));
        inputs.add(changed);
      }
      return saved.copyWith(inputs: inputs);
    });
  }
}

/// Inserts [input], or revives the soft-deleted input for the same month
/// and category (keeping its id). Shared with the category repository.
Future<MonthCategoryInput> insertOrReviveInput(
  AppDatabase db,
  MonthCategoryInput input,
) async {
  final t = db.monthCategoriesTable;
  final old =
      await (db.select(t)..where(
            (r) =>
                r.monthId.equals(input.monthId) &
                r.categoryId.equals(input.categoryId),
          ))
          .getSingleOrNull();
  if (old != null && old.deletedAt == null) {
    throw StateError('Input for ${input.categoryId} already exists');
  }
  final saved = MonthCategoryInput(
    id: old?.id ?? input.id,
    monthId: input.monthId,
    categoryId: input.categoryId,
    pct: input.pct,
    amount: input.amount,
    days: input.days,
    createdAt: old?.createdAt ?? input.createdAt,
    updatedAt: input.updatedAt,
  );
  await db.into(t).insertOnConflictUpdate(inputCompanion(saved));
  return saved;
}
