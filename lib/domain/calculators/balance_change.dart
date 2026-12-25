import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../models/budget_period.dart';
import '../models/category.dart';
import '../models/income_source.dart';
import '../models/period_budget.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';
import 'balance.dart';
import 'period_summary_batch.dart';

/// How today's balance differs from the balance the period before had after
/// the same number of days (PRD 6.12).
///
/// Transactions count up to that day. Pay from income sources and per-unit
/// costs have no date, so both periods count them in full, exactly as
/// [Balance] does.
class BalanceChange {
  const BalanceChange({required this.amount, required this.previous});

  /// Positive when the balance is higher than last time. Never zero.
  final Money amount;

  /// The period compared with.
  final BudgetPeriod previous;

  bool get isUp => amount.isPositive;

  /// The day of the period before [period] that is as far into it as [today]
  /// is into [period]. Its last day when it is too short to have that day.
  static DateTime sameDayBefore(BudgetPeriod period, DateTime today) {
    final previous = period.previous();
    final daysIn = today.difference(period.start).inDays;
    final day = previous.start.add(Duration(days: daysIn));
    return day.isAfter(previous.end) ? previous.end : day;
  }

  /// Null when there is nothing to compare with (the period before had no
  /// income and no transactions by that day), when either period still
  /// misses the workdays of a source paid per day, or when nothing changed.
  ///
  /// [current] is today's period. The rows may hold any periods; only the
  /// ones of the period before are used, through the same path as Budget.
  static BalanceChange? from({
    required PeriodResult current,
    required DateTime today,
    required List<Category> categories,
    required List<IncomeSource> sources,
    required List<Allocation> allocations,
    required List<PeriodIncome> periodIncomes,
    required List<PeriodBudget> periodBudgets,
    required List<Transaction> transactions,
  }) {
    final lastDay = sameDayBefore(current.period, today);
    final before = PeriodSummaryBatch.build(
      periods: [current.period.previous()],
      today: today,
      categories: categories,
      sources: sources,
      allocations: allocations,
      periodIncomes: periodIncomes,
      periodBudgets: periodBudgets,
      transactions: [
        for (final t in transactions)
          if (!t.occurredOn.isAfter(lastDay)) t,
      ],
    ).single;
    if (!before.isActive ||
        _isMissingWorkdays(before) ||
        _isMissingWorkdays(current)) {
      return null;
    }
    final amount = Balance.from(current).amount - Balance.from(before).amount;
    return amount.isZero
        ? null
        : BalanceChange(amount: amount, previous: before.period);
  }

  /// Whether a source paid per day has an entry in the period but no
  /// workdays yet. Its pay counts as zero until then, so a comparison would
  /// show a change that is not real. A typed 0 is an answer, not missing.
  static bool _isMissingWorkdays(PeriodResult result) =>
      result.summary.incomeLines.any(
        (line) =>
            line.source.payModel == PayModel.perDay &&
            line.entry != null &&
            line.entry!.units == null,
      );
}
