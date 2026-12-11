import 'income_mode.dart';
import 'month_ref.dart';
import 'sync_record.dart';

/// One category's values for one month. Which value is used depends on the
/// category's kind: [pct] (hundredths) for savings and percentage
/// categories, [amount] (centavos) for fixed ones, [days] for per-day ones.
///
/// A category is part of a month when the month has a live input for it.
class MonthCategoryInput implements SyncRecord {
  const MonthCategoryInput({
    required this.id,
    required this.monthId,
    required this.categoryId,
    this.pct,
    this.amount,
    this.days,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String monthId;
  final String categoryId;
  final int? pct;
  final int? amount;
  final int? days;

  @override
  final int createdAt;
  @override
  final int updatedAt;
  @override
  final int? deletedAt;

  MonthCategoryInput copyWith({
    int? Function()? pct,
    int? Function()? amount,
    int? Function()? days,
    int? updatedAt,
    int? Function()? deletedAt,
  }) => MonthCategoryInput(
    id: id,
    monthId: monthId,
    categoryId: categoryId,
    pct: pct != null ? pct() : this.pct,
    amount: amount != null ? amount() : this.amount,
    days: days != null ? days() : this.days,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );
}

/// One calendar month of a plan, with its income inputs and the values for
/// each of its categories. Money is centavos.
class PlanMonth implements SyncRecord {
  PlanMonth({
    required this.id,
    required this.planId,
    required this.year,
    required this.month,
    required this.incomeMode,
    this.monthlyIncome,
    this.dailyRate,
    required this.workdays,
    List<MonthCategoryInput> inputs = const [],
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  }) : inputs = List.unmodifiable(inputs);

  @override
  final String id;
  final String planId;
  final int year;
  final int month;

  /// Stored per month: changing the plan's mode leaves past months alone.
  final IncomeMode incomeMode;

  /// Used in [IncomeMode.fixedMonthly]. Null until set.
  final int? monthlyIncome;

  /// Used in [IncomeMode.dailyRate]. Null until set.
  final int? dailyRate;
  final int workdays;

  /// Every input row, deleted ones included; see [inputFor].
  final List<MonthCategoryInput> inputs;

  @override
  final int createdAt;
  @override
  final int updatedAt;
  @override
  final int? deletedAt;

  MonthRef get ref => MonthRef(year, month);

  /// Whether the user has entered this month's income. A typed ₱0 counts.
  bool get incomeSet => switch (incomeMode) {
    IncomeMode.fixedMonthly => monthlyIncome != null,
    IncomeMode.dailyRate => dailyRate != null,
  };

  /// This month's income; ₱0 while not set.
  int get income => switch (incomeMode) {
    IncomeMode.fixedMonthly => monthlyIncome ?? 0,
    IncomeMode.dailyRate => (dailyRate ?? 0) * workdays,
  };

  /// The live input for [categoryId], or null when the category is not part
  /// of this month.
  MonthCategoryInput? inputFor(String categoryId) => inputs
      .where((i) => i.categoryId == categoryId && !i.isDeleted)
      .firstOrNull;

  /// This month with [change] applied to the live input for [categoryId].
  /// Unchanged when the category is not part of this month.
  PlanMonth withInput(
    String categoryId,
    MonthCategoryInput Function(MonthCategoryInput input) change,
  ) => copyWith(
    inputs: [
      for (final i in inputs)
        i.categoryId == categoryId && !i.isDeleted ? change(i) : i,
    ],
  );

  PlanMonth copyWith({
    IncomeMode? incomeMode,
    int? Function()? monthlyIncome,
    int? Function()? dailyRate,
    int? workdays,
    List<MonthCategoryInput>? inputs,
    int? updatedAt,
    int? Function()? deletedAt,
  }) => PlanMonth(
    id: id,
    planId: planId,
    year: year,
    month: month,
    incomeMode: incomeMode ?? this.incomeMode,
    monthlyIncome: monthlyIncome != null ? monthlyIncome() : this.monthlyIncome,
    dailyRate: dailyRate != null ? dailyRate() : this.dailyRate,
    workdays: workdays ?? this.workdays,
    inputs: inputs ?? this.inputs,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );
}
