import 'dart:math' as math;

import '../budget_status.dart';
import 'category.dart';
import 'month_result.dart';
import 'percentages.dart';
import 'plan_entry.dart';
import 'plan_month.dart';
import 'sync_record.dart';

/// Applies the CLAUDE.md budget rules to one month.
///
/// [categories] may hold every category of the plan; only the ones with a
/// live input in [month] take part. [entries] are the month's entries.
MonthResult calculatePlanMonth({
  required PlanMonth month,
  required Iterable<Category> categories,
  Iterable<PlanEntry> entries = const [],
}) {
  final inMonth = [
    for (final c in categories)
      if (!c.isDeleted && month.inputFor(c.id) != null) c,
  ]..sort((a, b) => a.position.compareTo(b.position));

  final income = month.income;
  final budgets = <String, int>{};
  final actuals = <String, int>{};

  // 1. Fixed amounts, off the top.
  var fixedTotal = 0;
  for (final c in inMonth) {
    if (c.rule case FixedAmountRule(:final defaultAmount)) {
      final amount = month.inputFor(c.id)!.amount ?? defaultAmount;
      budgets[c.id] = amount;
      fixedTotal += amount;
    }
  }

  // 2. Per-day categories in order: each cap is a ceiling, clamped to what
  // is left, never an error.
  var available = income - fixedTotal;
  for (final c in inMonth) {
    if (c.rule case PerDayRule(:final ratePerDay, :final monthlyCap)) {
      final budget = math.min(monthlyCap, math.max(0, available));
      budgets[c.id] = budget;
      available -= budget;
      actuals[c.id] = (month.inputFor(c.id)!.days ?? 0) * ratePerDay;
    }
  }

  // 3. Percentages of what remains; the leftover goes to Savings.
  final distributable = math.max(0, available);
  var percentTotal = 0;
  var allocated = 0;
  var savingsBase = 0;
  String? savingsId;
  for (final c in inMonth) {
    final pct = switch (c.rule) {
      SavingsRule(:final defaultPct) ||
      PercentRule(:final defaultPct) => month.inputFor(c.id)!.pct ?? defaultPct,
      _ => null,
    };
    if (pct == null) continue;
    final budget = percentShare(distributable, pct);
    budgets[c.id] = budget;
    percentTotal += pct;
    allocated += budget;
    if (c.kind == CategoryKind.savings) {
      savingsId = c.id;
      savingsBase = budget;
    }
  }
  final unallocated = distributable - allocated;
  if (savingsId != null) {
    budgets[savingsId] = savingsBase + math.max(0, unallocated);
  }

  for (final c in inMonth) {
    if (c.kind.isItemized) actuals[c.id] = sumPlanEntries(entries, c.id);
  }

  final results = [
    for (final c in inMonth)
      CategoryResult(
        category: c,
        budget: budgets[c.id]!,
        actual: actuals[c.id]!,
        status: categoryStatus(c.kind, budgets[c.id]!, actuals[c.id]!),
      ),
  ];

  return MonthResult(
    income: income,
    incomeSet: month.incomeSet,
    fixedTotal: fixedTotal,
    distributable: distributable,
    savingsBase: savingsBase,
    unallocated: unallocated,
    percentTotal: percentTotal,
    categories: results,
    issues: [
      if (percentTotal > fullPercent)
        PlanIssue(PlanIssueType.overAllocated, amount: percentTotal),
      if (month.incomeSet && fixedTotal > income)
        PlanIssue(PlanIssueType.fixedCostsTooHigh, amount: fixedTotal - income),
      for (final r in results) ?_warningFor(r),
    ],
  );
}

/// How a category of [kind] is doing with [actual] against [budget].
///
/// Savings is a goal. Percentage categories warn above 90%; fixed and
/// per-day categories only when over (paying rent exactly is normal).
BudgetStatus categoryStatus(CategoryKind kind, int budget, int actual) {
  if (kind == CategoryKind.savings) {
    return actual >= budget ? BudgetStatus.goalReached : BudgetStatus.belowGoal;
  }
  if (actual > budget) return BudgetStatus.overBudget;
  // "Above 90%" compared in integers: actual / budget > 0.9.
  if (kind == CategoryKind.percent && actual * 10 > budget * 9) {
    return BudgetStatus.nearLimit;
  }
  return BudgetStatus.onTrack;
}

PlanIssue? _warningFor(CategoryResult r) {
  final id = r.category.id;
  return switch (r.status) {
    BudgetStatus.overBudget => PlanIssue(
      r.category.kind == CategoryKind.perDay
          ? PlanIssueType.capExceeded
          : PlanIssueType.overBudget,
      categoryId: id,
      amount: r.actual - r.budget,
    ),
    BudgetStatus.nearLimit => PlanIssue(
      PlanIssueType.nearLimit,
      categoryId: id,
    ),
    _ => null,
  };
}
