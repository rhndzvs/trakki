import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/ids/uuid_generator.dart';
import 'package:trakki/data/plan/repositories/category_repository.dart';
import 'package:trakki/data/plan/repositories/plan_backup_repository.dart';
import 'package:trakki/data/plan/repositories/plan_entry_repository.dart';
import 'package:trakki/data/plan/repositories/plan_month_repository.dart';
import 'package:trakki/data/plan/repositories/plan_repository.dart';
import 'package:trakki/data/plan/repositories/plan_setup_repository.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import 'plan_fixtures.dart';
import 'test_database.dart';

/// Predictable ids that are still valid UUIDs, so backups accept them:
/// `00000000-0000-4000-8000-000000000001`, ...
class UuidSequence implements IdGenerator {
  var _next = 1;

  @override
  String newId() =>
      '00000000-0000-4000-8000-${(_next++).toString().padLeft(12, '0')}';
}

/// An in-memory database with every Stage 1 repository, a fixed clock and
/// predictable ids.
class PlanStore {
  /// Pass [db] to work on a database a widget test already uses.
  /// Its ids are then random, so several stores on one database never
  /// clash.
  PlanStore({DateTime? now, AppDatabase? db})
    : clock = FixedClock(now ?? DateTime(2026, 12, 15, 9)),
      ids = db == null ? UuidSequence() : UuidV4Generator(),
      db = db ?? testDatabase();

  final AppDatabase db;
  final FixedClock clock;
  final IdGenerator ids;

  late final plans = DriftPlanRepository(db, ids: ids, clock: clock);
  late final categories = DriftCategoryRepository(db, ids: ids, clock: clock);
  late final months = DriftPlanMonthRepository(db, ids: ids, clock: clock);
  late final entries = DriftPlanEntryRepository(db, ids: ids, clock: clock);
  late final backup = DriftPlanBackupRepository(db, ids: ids, clock: clock);
  late final setup = DriftPlanSetupRepository(db, ids: ids, clock: clock);

  /// Moves the clock on by [minutes], so the next write has a later stamp.
  void tick([int minutes = 1]) =>
      clock.time = clock.time.add(Duration(minutes: minutes));

  /// Saves a completed [preset] plan starting Nov 3, 2026, with a ₱20,000
  /// monthly income, and creates its months up to today (Nov and Dec).
  Future<SeededPlan> seed({PlanPreset preset = PlanPreset.employee}) async {
    final d = completeDraft(preset, today: DateTime(2026, 11, 3));
    final built = await plans.create(
      PlanDraft(
        name: d.name,
        startDate: d.startDate,
        endDate: d.endDate,
        incomeMode: IncomeMode.fixedMonthly,
        defaultMonthlyIncome: 2000000,
        categories: d.categories,
      ),
    );
    final created = await months.ensureMonths(
      plan: built.plan,
      categories: built.categories,
      today: clock.today,
    );
    tick();
    return SeededPlan(built.plan, built.categories, created);
  }

  Future<void> close() => db.close();
}

class SeededPlan {
  SeededPlan(this.plan, this.categories, this.months);

  final Plan plan;
  final List<Category> categories;
  final List<PlanMonth> months;

  Category operator [](String name) =>
      categories.firstWhere((c) => c.name == name);

  PlanMonth month(int year, int month) =>
      months.firstWhere((m) => m.year == year && m.month == month);
}

/// Seeding and reading an Intern plan, the way setup saves one, for widget
/// tests that start after setup.
extension InternSeed on PlanStore {
  /// Saves the Intern plan from Nov 3, 2026 to May 3, 2027 with the Intern
  /// defaults and a ₱500 daily rate (pass null for none), with its months.
  Future<Plan> seedIntern({int? dailyRate = 50000, DateTime? start}) =>
      setup.create(
        internDraft(dailyRate: dailyRate, start: start),
        today: clock.today,
      );

  Future<Plan> get activePlan async => (await plans.getActive())!;

  Future<Category> category(String name) async =>
      (await categories.getAll((await activePlan).id))
          .firstWhere((c) => c.name == name);

  Future<PlanMonth> storedMonth(int year, int month) async =>
      (await months.getAll((await activePlan).id))
          .firstWhere((m) => m.year == year && m.month == month);

  /// Sets [name]'s days (per-day), percentage (hundredths) or amount in
  /// [year]/[month].
  Future<PlanMonth> setValue(
    int year,
    int month,
    String name,
    int value,
  ) async {
    final m = await storedMonth(year, month);
    final c = await category(name);
    return months.update(
      m.withInput(
        c.id,
        (i) => switch (c.kind) {
          CategoryKind.perDay => i.copyWith(days: () => value),
          CategoryKind.fixedAmount => i.copyWith(amount: () => value),
          _ => i.copyWith(pct: () => value),
        },
      ),
    );
  }

  /// Adds an entry of [amount] centavos to [name] in [year]/[month].
  Future<PlanEntry> addEntry(
    int year,
    int month,
    String name,
    int amount, {
    String note = '',
    int day = 5,
  }) async => entries.add(
    monthId: (await storedMonth(year, month)).id,
    categoryId: (await category(name)).id,
    date: DateTime.utc(year, month, day),
    note: note,
    amount: amount,
  );
}
