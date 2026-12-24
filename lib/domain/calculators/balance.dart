import '../../core/money/money.dart';
import 'period_summary_batch.dart';

/// One period's income, expenses, and what is left of the income
/// (PRD 6.12). Money saved is not an expense, so it stays in the balance.
///
/// Built from the same `PeriodSummary` as the Budget screen.
class Balance {
  const Balance({required this.income, required this.expenses});

  /// Follows Home's active-period rule (PRD 6.8): a period with no income
  /// and no transactions counts nothing, even with onsite days entered, so
  /// [expenses] is always what Home calls Total spent.
  factory Balance.from(PeriodResult result) => result.isActive
      ? Balance(
          income: result.summary.totalIncome,
          expenses: result.summary.totalSpent,
        )
      : const Balance(income: Money.zero, expenses: Money.zero);

  final Money income;

  /// Spending and rate × quantity categories. Never savings.
  final Money expenses;

  /// Derived, so the three amounts always add up.
  Money get amount => income - expenses;

  bool get isBelowZero => amount.isNegative;
}
