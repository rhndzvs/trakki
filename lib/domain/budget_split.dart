import 'budget_category.dart';
import 'budget_issue.dart';
import 'month_budget.dart';

/// One category's piece of a month's allowance.
class SplitSlice {
  const SplitSlice({
    required this.category,
    required this.amount,
    required this.shareBasisPoints,
  });

  final BudgetCategory category;

  /// The category's budget, in centavos.
  final int amount;

  /// Share of the allowance in hundredths of a percent (2500 = 25%). The
  /// four shares always add up to exactly 10000 when there is an allowance.
  final int shareBasisPoints;
}

/// How a month's allowance is shared between the four budgets, for the
/// dashboard donut. Money is centavos.
class BudgetSplit {
  const BudgetSplit({
    required this.allowance,
    required this.slices,
    this.overAllocatedBasisPoints,
  });

  final int allowance;

  /// One per category, in [BudgetCategory.values] order, zero amounts
  /// included so the legend always lists all four.
  final List<SplitSlice> slices;

  /// When the percentages add up to more than 100: their total in hundredths
  /// of a percent. The budgets then add up to more than the allowance and
  /// cannot be drawn as one whole.
  final int? overAllocatedBasisPoints;

  bool get isOverAllocated => overAllocatedBasisPoints != null;

  /// No allowance yet (usually no daily rate), so nothing to split.
  bool get isEmpty => allowance == 0;

  /// True when there is a whole to draw.
  bool get canDraw => !isEmpty && !isOverAllocated;
}

/// Splits [budget]'s allowance into Commute, Savings, Wants and Family
/// Support. When the split is valid the four budgets add up to exactly the
/// allowance, since any leftover is already part of Savings.
BudgetSplit budgetSplitOf(MonthBudget budget) {
  final amounts = [for (final c in BudgetCategory.values) budget[c].budget];
  final shares = _sharesOf(amounts);
  return BudgetSplit(
    allowance: budget.monthlyAllowance,
    overAllocatedBasisPoints: budget.issues
        .where((i) => i.type == IssueType.overAllocated)
        .firstOrNull
        ?.amount,
    slices: [
      for (var i = 0; i < amounts.length; i++)
        SplitSlice(
          category: BudgetCategory.values[i],
          amount: amounts[i],
          shareBasisPoints: shares[i],
        ),
    ],
  );
}

/// Shares in basis points that add up to exactly 10000 (largest remainder
/// method), or all zero when [amounts] add up to zero.
List<int> _sharesOf(List<int> amounts) {
  final total = amounts.fold(0, (s, a) => s + a);
  if (total <= 0) return List.filled(amounts.length, 0);

  final shares = [for (final a in amounts) a * 10000 ~/ total];
  final remainders = [
    for (var i = 0; i < amounts.length; i++)
      (index: i, rest: amounts[i] * 10000 % total),
  ]..sort((a, b) => b.rest.compareTo(a.rest));

  var missing = 10000 - shares.fold(0, (s, v) => s + v);
  for (final r in remainders) {
    if (missing == 0) break;
    shares[r.index]++;
    missing--;
  }
  return shares;
}
