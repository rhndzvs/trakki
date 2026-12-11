import 'month_result.dart';
import 'percentages.dart';

/// One category's piece of a month's income, for the donut.
class PlanSplitSlice {
  const PlanSplitSlice({
    required this.categoryId,
    required this.amount,
    required this.shareBasisPoints,
  });

  final String categoryId;

  /// The category's budget, in centavos.
  final int amount;

  /// Share of the whole in hundredths of a percent. The shares add up to
  /// exactly 10000 whenever there is something to split.
  final int shareBasisPoints;
}

/// How a month's income is shared between its categories.
class PlanSplit {
  const PlanSplit({
    required this.income,
    required this.slices,
    this.blockingIssue,
  });

  final int income;

  /// One per category in the month, in position order, ₱0 ones included so
  /// the legend lists every category.
  final List<PlanSplitSlice> slices;

  /// The first error (over 100%, or fixed costs above the income). The
  /// budgets then don't make up the income and can't be drawn as one whole.
  final PlanIssue? blockingIssue;

  bool get isEmpty => income == 0;

  bool get canDraw => !isEmpty && blockingIssue == null;
}

/// When the month has no errors, its budgets add up to exactly the income,
/// since any leftover is already part of Savings.
PlanSplit planSplitOf(MonthResult result) {
  final amounts = [for (final c in result.categories) c.budget];
  final shares = _sharesOf(amounts);
  return PlanSplit(
    income: result.income,
    blockingIssue: result.issues
        .where((i) => i.severity == PlanIssueSeverity.error)
        .firstOrNull,
    slices: [
      for (var i = 0; i < amounts.length; i++)
        PlanSplitSlice(
          categoryId: result.categories[i].category.id,
          amount: amounts[i],
          shareBasisPoints: shares[i],
        ),
    ],
  );
}

/// Shares that add up to exactly [fullPercent] (largest remainder method),
/// or all zero when [amounts] add up to zero.
List<int> _sharesOf(List<int> amounts) {
  final total = amounts.fold(0, (s, a) => s + a);
  if (total <= 0) return List.filled(amounts.length, 0);

  final shares = [for (final a in amounts) a * fullPercent ~/ total];
  final remainders = [
    for (var i = 0; i < amounts.length; i++)
      (index: i, rest: amounts[i] * fullPercent % total),
  ]..sort((a, b) => b.rest.compareTo(a.rest));

  var missing = fullPercent - shares.fold(0, (s, v) => s + v);
  for (final r in remainders) {
    if (missing == 0) break;
    shares[r.index]++;
    missing--;
  }
  return shares;
}
