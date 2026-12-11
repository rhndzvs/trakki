import '../../domain/plan/plan_domain.dart';

/// Last line of defense before writing Stage 1 data. The UI validates first
/// and shows friendly messages; these throw [ArgumentError] only if invalid
/// data slips through. They use the same domain rules as the UI.

void checkPlan(Plan p) {
  final problems = PlanDraft(
    name: p.name,
    startDate: p.startDate,
    endDate: p.endDate,
    incomeMode: p.incomeMode,
    defaultMonthlyIncome: p.defaultMonthlyIncome,
    defaultDailyRate: p.defaultDailyRate,
    categories: const [],
  ).planProblems;
  if (problems.isNotEmpty) throw ArgumentError('Invalid plan: $problems');
}

void checkCategory(Category c) {
  final problems = c.toDraft().problems;
  if (problems.isNotEmpty) throw ArgumentError('Invalid category: $problems');
}

/// [active] are the categories that count toward the limit this month.
void checkCategoryList(List<Category> active) {
  final problems = validateCategoryList([for (final c in active) c.summary]);
  if (problems.isNotEmpty) {
    throw ArgumentError('Invalid categories: $problems');
  }
}

void checkMonth(PlanMonth m) {
  final problems = validatePlanMonth(m);
  if (problems.isNotEmpty) throw ArgumentError('Invalid month: $problems');
}

void checkEntry(
  PlanEntry e, {
  required Category category,
  required PlanMonth month,
}) {
  if (month.inputFor(category.id) == null) {
    throw ArgumentError('Category ${category.id} is not part of this month');
  }
  final problems = validatePlanEntry(e, category: category, month: month.ref);
  if (problems.isNotEmpty) throw ArgumentError('Invalid entry: $problems');
}
