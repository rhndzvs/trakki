import '../calendar.dart';
import 'category.dart';
import 'category_draft.dart';
import 'clock.dart';
import 'id_generator.dart';
import 'income_mode.dart';
import 'plan.dart';

enum PlanProblem { nameEmpty, nameTooLong, endBeforeStart, negativeIncome }

const maxPlanNameLength = 40;

/// A plan as set up step by step, before it is saved. Income values may be
/// empty ("Skip for now"); categories must all be complete.
class PlanDraft {
  const PlanDraft({
    required this.name,
    required this.startDate,
    this.endDate,
    required this.incomeMode,
    this.defaultMonthlyIncome,
    this.defaultDailyRate,
    required this.categories,
  });

  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final IncomeMode incomeMode;
  final int? defaultMonthlyIncome;
  final int? defaultDailyRate;

  /// In display order.
  final List<CategoryDraft> categories;

  List<PlanProblem> get planProblems {
    final trimmed = name.trim();
    final end = endDate;
    return [
      if (trimmed.isEmpty) PlanProblem.nameEmpty,
      if (trimmed.runes.length > maxPlanNameLength) PlanProblem.nameTooLong,
      // Compared as calendar days, whatever time zone the dates came in.
      if (end != null && dateOnly(end).isBefore(dateOnly(startDate)))
        PlanProblem.endBeforeStart,
      if ((defaultMonthlyIncome ?? 0) < 0 || (defaultDailyRate ?? 0) < 0)
        PlanProblem.negativeIncome,
    ];
  }

  /// Problems per category, by index. Categories without problems are left
  /// out.
  Map<int, List<CategoryProblem>> get categoryProblems => {
    for (var i = 0; i < categories.length; i++)
      if (categories[i].problems.isNotEmpty) i: categories[i].problems,
  };

  List<CategoryListProblem> get listProblems =>
      validateCategoryList([for (final c in categories) c.summary]);

  bool get isValid =>
      planProblems.isEmpty && categoryProblems.isEmpty && listProblems.isEmpty;

  /// The plan and its categories, with new ids and timestamps. Names are
  /// trimmed. Throws [StateError] unless [isValid].
  ({Plan plan, List<Category> categories}) build({
    required IdGenerator ids,
    required Clock clock,
  }) {
    if (!isValid) throw StateError('Plan draft is not valid');
    final now = clock.nowMillis;
    final plan = Plan(
      id: ids.newId(),
      name: name.trim(),
      startDate: startDate,
      endDate: endDate,
      incomeMode: incomeMode,
      defaultMonthlyIncome: defaultMonthlyIncome,
      defaultDailyRate: defaultDailyRate,
      createdAt: now,
      updatedAt: now,
    );
    return (
      plan: plan,
      categories: [
        for (var i = 0; i < categories.length; i++)
          Category(
            id: ids.newId(),
            planId: plan.id,
            name: categories[i].name.trim(),
            colorKey: categories[i].colorKey,
            iconKey: categories[i].iconKey,
            position: i,
            rule: categories[i].toRule()!,
            createdAt: now,
            updatedAt: now,
          ),
      ],
    );
  }
}
