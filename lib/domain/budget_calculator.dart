import 'budget_category.dart';
import 'budget_issue.dart';
import 'budget_status.dart';
import 'category_budget.dart';
import 'entry.dart';
import 'money.dart';
import 'month_budget.dart';
import 'month_inputs.dart';

/// Applies the CLAUDE.md budget rules to one month.
MonthBudget calculateMonth({
  required MonthInputs inputs,
  required int commuteRatePerDay,
  required int maxMonthlyCommuteBudget,
  Iterable<Entry> entries = const [],
}) {
  final allowance = (inputs.dailyRate ?? 0) * inputs.internshipDays;
  final commuteBudget = allowance < maxMonthlyCommuteBudget
      ? allowance
      : maxMonthlyCommuteBudget;
  final actualCommute = inputs.onsiteDays * commuteRatePerDay;
  final distributable = allowance - commuteBudget;

  final savingsBase = percentOf(distributable, inputs.savingsPct);
  final wantsBudget = percentOf(distributable, inputs.wantsPct);
  final familyBudget = percentOf(distributable, inputs.familyPct);
  final unallocated =
      distributable - (savingsBase + wantsBudget + familyBudget);
  final savingsBudget = savingsBase + (unallocated > 0 ? unallocated : 0);

  final budgets = {
    BudgetCategory.commute: commuteBudget,
    BudgetCategory.savings: savingsBudget,
    BudgetCategory.wants: wantsBudget,
    BudgetCategory.familySupport: familyBudget,
  };
  final actuals = {
    BudgetCategory.commute: actualCommute,
    for (final c in BudgetCategory.itemized) c: sumEntries(entries, c),
  };

  final categories = {
    for (final c in BudgetCategory.values)
      c: CategoryBudget(
        category: c,
        budget: budgets[c]!,
        actual: actuals[c]!,
        status: _status(c, budgets[c]!, actuals[c]!),
      ),
  };

  final pctTotal =
      percentToBasisPoints(inputs.savingsPct) +
      percentToBasisPoints(inputs.wantsPct) +
      percentToBasisPoints(inputs.familyPct);

  final issues = <BudgetIssue>[
    if (pctTotal > 10000)
      BudgetIssue(IssueType.overAllocated, amount: pctTotal),
    if (actualCommute > commuteBudget)
      BudgetIssue(
        IssueType.commuteOverBudget,
        category: BudgetCategory.commute,
        amount: actualCommute - commuteBudget,
      ),
    for (final c in [BudgetCategory.wants, BudgetCategory.familySupport])
      if (categories[c]!.status == BudgetStatus.overBudget)
        BudgetIssue(
          IssueType.overBudget,
          category: c,
          amount: -categories[c]!.remaining,
        )
      else if (categories[c]!.status == BudgetStatus.nearLimit)
        BudgetIssue(IssueType.nearLimit, category: c),
  ];

  return MonthBudget(
    monthlyAllowance: allowance,
    commuteBudget: commuteBudget,
    distributable: distributable,
    savingsBase: savingsBase,
    unallocated: unallocated,
    categories: categories,
    issues: issues,
  );
}

BudgetStatus _status(BudgetCategory category, int budget, int actual) {
  if (category == BudgetCategory.savings) {
    return actual >= budget ? BudgetStatus.goalReached : BudgetStatus.belowGoal;
  }
  if (actual > budget) return BudgetStatus.overBudget;
  // "Above 90%" of budget, compared in integers: actual / budget > 0.9.
  if (category != BudgetCategory.commute && actual * 10 > budget * 9) {
    return BudgetStatus.nearLimit;
  }
  return BudgetStatus.onTrack;
}
