import 'package:trakki/domain/plan/plan_domain.dart';

/// A clock stopped at [time].
class FixedClock implements Clock {
  FixedClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

/// Predictable ids: `id-1`, `id-2`, ...
class SequentialIds implements IdGenerator {
  var _next = 1;

  @override
  String newId() => 'id-${_next++}';
}

/// A saved plan with its categories, for building months and entries in
/// tests.
class PlanFixture {
  PlanFixture(PlanDraft draft, {DateTime? now})
    : clock = FixedClock(now ?? DateTime.utc(2026, 11, 15, 9)) {
    final built = draft.build(ids: ids, clock: clock);
    plan = built.plan;
    categories = built.categories;
  }

  final ids = SequentialIds();
  final FixedClock clock;
  late Plan plan;
  late List<Category> categories;

  Category operator [](String name) =>
      categories.firstWhere((c) => c.name == name);

  /// A month built the way the app builds new months, then changed:
  /// [income] sets the monthly income or daily rate (by the month's mode),
  /// and [values] sets each named category's percentage (hundredths),
  /// amount (centavos) or days, by its kind.
  PlanMonth month(
    MonthRef ref, {
    IncomeMode? mode,
    int? income,
    bool clearIncome = false,
    int? workdays,
    Map<String, int> values = const {},
  }) {
    var m = newPlanMonth(
      plan: plan,
      month: ref,
      categories: categories,
      ids: ids,
      clock: clock,
    );
    final useMode = mode ?? m.incomeMode;
    m = m.copyWith(
      incomeMode: useMode,
      workdays: workdays,
      monthlyIncome:
          useMode == IncomeMode.fixedMonthly && (income != null || clearIncome)
          ? () => income
          : null,
      dailyRate:
          useMode == IncomeMode.dailyRate && (income != null || clearIncome)
          ? () => income
          : null,
      inputs: [for (final input in m.inputs) _apply(input, values)],
    );
    return m;
  }

  MonthCategoryInput _apply(MonthCategoryInput input, Map<String, int> values) {
    final c = categories.firstWhere((c) => c.id == input.categoryId);
    final v = values[c.name];
    if (v == null) return input;
    return switch (c.kind) {
      CategoryKind.savings ||
      CategoryKind.percent => input.copyWith(pct: () => v),
      CategoryKind.fixedAmount => input.copyWith(amount: () => v),
      CategoryKind.perDay => input.copyWith(days: () => v),
    };
  }

  /// An entry of [amount] centavos in category [name] of [month].
  PlanEntry entry(PlanMonth month, String name, int amount, {int day = 5}) =>
      PlanEntry(
        id: ids.newId(),
        monthId: month.id,
        categoryId: this[name].id,
        date: DateTime.utc(month.year, month.month, day),
        note: 'test',
        amount: amount,
        createdAt: clock.nowMillis,
        updatedAt: clock.nowMillis,
      );

  MonthResult calc(PlanMonth month, [List<PlanEntry> entries = const []]) =>
      calculatePlanMonth(
        month: month,
        categories: categories,
        entries: entries,
      );
}

/// A draft with complete values for [preset], so it can be built.
PlanDraft completeDraft(PlanPreset preset, {DateTime? today}) {
  final draft = presetDraft(preset, today ?? DateTime.utc(2026, 11, 3));
  return PlanDraft(
    name: draft.name,
    startDate: draft.startDate,
    endDate: draft.endDate,
    incomeMode: draft.incomeMode,
    defaultMonthlyIncome: draft.defaultMonthlyIncome,
    defaultDailyRate: draft.defaultDailyRate,
    categories: [
      for (final c in draft.categories)
        c.copyWith(
          defaultAmount: () => c.defaultAmount ?? 600000,
          ratePerDay: () => c.ratePerDay ?? 10000,
          monthlyCap: () => c.monthlyCap ?? 200000,
        ),
    ],
  );
}

/// The plan setup saves for the Intern preset: start Nov 3, 2026, end
/// May 3, 2027, Intern defaults, and [dailyRate] centavos (₱500 unless
/// given; pass null for none).
PlanDraft internDraft({DateTime? start, int? dailyRate = 50000}) {
  final d = presetDraft(PlanPreset.intern, start ?? DateTime.utc(2026, 11, 3));
  return PlanDraft(
    name: d.name,
    startDate: d.startDate,
    endDate: d.endDate,
    incomeMode: d.incomeMode,
    defaultDailyRate: dailyRate,
    categories: d.categories,
  );
}
