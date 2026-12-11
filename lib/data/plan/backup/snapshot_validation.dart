import '../../../domain/plan/plan_domain.dart';
import '../../ids/uuid_generator.dart';

/// Color and icon tokens: lowercase letters and underscores, as in
/// DESIGN.md. Unknown tokens are allowed (the UI falls back), malformed
/// ones are not.
final tokenPattern = RegExp(r'^[a-z][a-z_]{0,31}$');

/// Everything wrong with [s] as stored data, or an empty list. Checks what
/// the app itself guarantees when it saves: well-formed unique ids, live
/// records only, valid values, and references that hold together.
List<String> validatePlanSnapshot(PlanSnapshot s) {
  final problems = <String>[];
  final ids = <String>{};

  void record(SyncRecord r, String at) {
    if (!uuidPattern.hasMatch(r.id)) problems.add('$at.id is not a UUID');
    if (!ids.add(r.id)) problems.add('$at.id repeats');
    if (r.createdAt < 0 || r.updatedAt < r.createdAt) {
      problems.add('$at timestamps');
    }
    if (r.deletedAt != null) problems.add('$at is deleted');
  }

  // Plan.
  record(s.plan, 'plan');
  final planProblems = PlanDraft(
    name: s.plan.name,
    startDate: s.plan.startDate,
    endDate: s.plan.endDate,
    incomeMode: s.plan.incomeMode,
    defaultMonthlyIncome: s.plan.defaultMonthlyIncome,
    defaultDailyRate: s.plan.defaultDailyRate,
    categories: const [],
  ).planProblems;
  if (planProblems.isNotEmpty) problems.add('plan: $planProblems');

  // Categories.
  final categories = {for (final c in s.categories) c.id: c};
  final positions = <int>{};
  for (final (i, c) in s.categories.indexed) {
    final at = 'categories[$i]';
    record(c, at);
    if (c.planId != s.plan.id) problems.add('$at.planId');
    if (c.toDraft().problems case final p when p.isNotEmpty) {
      problems.add('$at: $p');
    }
    if (!tokenPattern.hasMatch(c.colorKey)) problems.add('$at.color');
    if (!tokenPattern.hasMatch(c.iconKey)) problems.add('$at.icon');
    if (c.position < 0 || !positions.add(c.position)) {
      problems.add('$at.position');
    }
    if (c.kind == CategoryKind.savings && c.archivedFrom != null) {
      problems.add('$at: Savings is archived');
    }
  }
  if (s.categories.where((c) => c.kind == CategoryKind.savings).length != 1) {
    problems.add('categories: not exactly one Savings');
  }
  final inUse = [
    for (final c in s.categories)
      if (c.archivedFrom == null) c.summary,
  ];
  if (validateCategoryList(inUse) case final p when p.isNotEmpty) {
    problems.add('categories: $p');
  }

  // Months and their category inputs.
  final months = <String, PlanMonth>{};
  final keys = <MonthRef>{};
  for (final (i, m) in s.months.indexed) {
    final at = 'months[$i]';
    record(m, at);
    months[m.id] = m;
    if (m.planId != s.plan.id) problems.add('$at.planId');
    if (m.year < 2000 || m.year > 2100) problems.add('$at.year');
    if (!keys.add(m.ref)) problems.add('$at repeats ${m.ref}');
    if (validatePlanMonth(m) case final p when p.isNotEmpty) {
      problems.add('$at: $p');
    }
    if (m.inputs.length > maxCategories) problems.add('$at: too many');
    final seen = <String>{};
    for (final (j, input) in m.inputs.indexed) {
      final where = '$at.categories[$j]';
      record(input, where);
      if (input.monthId != m.id) problems.add('$where.monthId');
      if (!seen.add(input.categoryId)) problems.add('$where repeats');
      final c = categories[input.categoryId];
      if (c == null) {
        problems.add('$where.categoryId');
        continue;
      }
      final fits = switch (c.kind) {
        CategoryKind.savings || CategoryKind.percent =>
          input.pct != null && input.amount == null && input.days == null,
        CategoryKind.fixedAmount =>
          input.amount != null && input.pct == null && input.days == null,
        CategoryKind.perDay =>
          input.days != null && input.pct == null && input.amount == null,
      };
      if (!fits) problems.add('$where: values do not fit ${c.kind.name}');
    }
    final hasSavings = m.inputs.any(
      (x) => categories[x.categoryId]?.kind == CategoryKind.savings,
    );
    if (!hasSavings) problems.add('$at: no Savings');
  }

  // Entries.
  for (final (i, e) in s.entries.indexed) {
    final at = 'entries[$i]';
    record(e, at);
    final m = months[e.monthId];
    final c = categories[e.categoryId];
    if (m == null || c == null || m.inputFor(c.id) == null) {
      problems.add('$at: month or category');
      continue;
    }
    if (validatePlanEntry(e, category: c, month: m.ref) case final p
        when p.isNotEmpty) {
      problems.add('$at: $p');
    }
  }
  return problems;
}
