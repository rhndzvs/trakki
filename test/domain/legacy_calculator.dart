/// A FROZEN copy of the internship-only calculator (`calculateMonth` in
/// `lib/domain/budget_calculator.dart` as of Phase 1b), with its own small
/// types, so it keeps working after Phase 3b deletes the old domain.
///
/// Do not change this file to make a test pass: it is the reference the
/// Intern preset must match exactly.
library;

enum LegacyCategory { commute, savings, wants, familySupport }

/// Inputs of one month plus the global commute settings. Money is centavos;
/// percentages are doubles with at most 2 decimals, as the old app stored.
class LegacyInputs {
  const LegacyInputs({
    required this.dailyRate,
    required this.internshipDays,
    required this.onsiteDays,
    required this.savingsPct,
    required this.wantsPct,
    required this.familyPct,
    this.commuteRatePerDay = 22000,
    this.maxMonthlyCommuteBudget = 176000,
  });

  final int? dailyRate;
  final int internshipDays;
  final int onsiteDays;
  final double savingsPct;
  final double wantsPct;
  final double familyPct;
  final int commuteRatePerDay;
  final int maxMonthlyCommuteBudget;
}

class LegacyEntry {
  const LegacyEntry(this.category, this.amount);

  final LegacyCategory category;
  final int amount;
}

enum LegacyIssueType { overAllocated, commuteOverBudget, overBudget, nearLimit }

enum LegacyStatus { onTrack, nearLimit, overBudget, goalReached, belowGoal }

class LegacyIssue {
  const LegacyIssue(this.type, {this.category, this.amount});

  final LegacyIssueType type;
  final LegacyCategory? category;
  final int? amount;

  @override
  String toString() => 'LegacyIssue($type, $category, $amount)';
}

class LegacyCategoryResult {
  const LegacyCategoryResult(this.budget, this.actual, this.status);

  final int budget;
  final int actual;
  final LegacyStatus status;

  int get remaining => budget - actual;
}

class LegacyResult {
  const LegacyResult({
    required this.monthlyAllowance,
    required this.commuteBudget,
    required this.distributable,
    required this.savingsBase,
    required this.unallocated,
    required this.categories,
    required this.issues,
  });

  final int monthlyAllowance;
  final int commuteBudget;
  final int distributable;
  final int savingsBase;
  final int unallocated;
  final Map<LegacyCategory, LegacyCategoryResult> categories;
  final List<LegacyIssue> issues;

  int get leftToSpend =>
      categories[LegacyCategory.wants]!.remaining +
      categories[LegacyCategory.familySupport]!.remaining;
}

int _basisPoints(double percent) => (percent * 100).round();

int _percentOf(int amount, double percent) =>
    amount * _basisPoints(percent) ~/ 10000;

LegacyResult legacyCalculate(
  LegacyInputs inputs, [
  List<LegacyEntry> entries = const [],
]) {
  final allowance = (inputs.dailyRate ?? 0) * inputs.internshipDays;
  final commuteBudget = allowance < inputs.maxMonthlyCommuteBudget
      ? allowance
      : inputs.maxMonthlyCommuteBudget;
  final actualCommute = inputs.onsiteDays * inputs.commuteRatePerDay;
  final distributable = allowance - commuteBudget;

  final savingsBase = _percentOf(distributable, inputs.savingsPct);
  final wantsBudget = _percentOf(distributable, inputs.wantsPct);
  final familyBudget = _percentOf(distributable, inputs.familyPct);
  final unallocated =
      distributable - (savingsBase + wantsBudget + familyBudget);
  final savingsBudget = savingsBase + (unallocated > 0 ? unallocated : 0);

  int sum(LegacyCategory c) =>
      entries.where((e) => e.category == c).fold(0, (s, e) => s + e.amount);

  final budgets = {
    LegacyCategory.commute: commuteBudget,
    LegacyCategory.savings: savingsBudget,
    LegacyCategory.wants: wantsBudget,
    LegacyCategory.familySupport: familyBudget,
  };
  final actuals = {
    LegacyCategory.commute: actualCommute,
    LegacyCategory.savings: sum(LegacyCategory.savings),
    LegacyCategory.wants: sum(LegacyCategory.wants),
    LegacyCategory.familySupport: sum(LegacyCategory.familySupport),
  };
  final categories = {
    for (final c in LegacyCategory.values)
      c: LegacyCategoryResult(
        budgets[c]!,
        actuals[c]!,
        _status(c, budgets[c]!, actuals[c]!),
      ),
  };

  final pctTotal =
      _basisPoints(inputs.savingsPct) +
      _basisPoints(inputs.wantsPct) +
      _basisPoints(inputs.familyPct);

  final issues = <LegacyIssue>[
    if (pctTotal > 10000)
      LegacyIssue(LegacyIssueType.overAllocated, amount: pctTotal),
    if (actualCommute > commuteBudget)
      LegacyIssue(
        LegacyIssueType.commuteOverBudget,
        category: LegacyCategory.commute,
        amount: actualCommute - commuteBudget,
      ),
    for (final c in [LegacyCategory.wants, LegacyCategory.familySupport])
      if (categories[c]!.status == LegacyStatus.overBudget)
        LegacyIssue(
          LegacyIssueType.overBudget,
          category: c,
          amount: -categories[c]!.remaining,
        )
      else if (categories[c]!.status == LegacyStatus.nearLimit)
        LegacyIssue(LegacyIssueType.nearLimit, category: c),
  ];

  return LegacyResult(
    monthlyAllowance: allowance,
    commuteBudget: commuteBudget,
    distributable: distributable,
    savingsBase: savingsBase,
    unallocated: unallocated,
    categories: categories,
    issues: issues,
  );
}

LegacyStatus _status(LegacyCategory category, int budget, int actual) {
  if (category == LegacyCategory.savings) {
    return actual >= budget ? LegacyStatus.goalReached : LegacyStatus.belowGoal;
  }
  if (actual > budget) return LegacyStatus.overBudget;
  if (category != LegacyCategory.commute && actual * 10 > budget * 9) {
    return LegacyStatus.nearLimit;
  }
  return LegacyStatus.onTrack;
}
