import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';

/// Income for a budget period (PRD.md section 6.2).
///
/// Counts every source it is given, archived or not. Callers choose which
/// sources apply to a period.
abstract final class IncomeCalculator {
  /// Fixed sources give their amount. Per-day sources give the daily rate
  /// times the workdays entered for [period]; no entry means zero.
  static Money incomeForSource(
    IncomeSource source,
    BudgetPeriod period,
    List<PeriodIncome> periodIncomes,
  ) {
    switch (source.payModel) {
      case PayModel.fixed:
        return source.amount;
      case PayModel.perDay:
        final units = _unitsFor(source.id, period.key, periodIncomes);
        return units == null ? Money.zero : source.amount.times(units);
    }
  }

  /// Every source's income plus one-off income transactions in [period].
  /// Expense transactions are ignored.
  static Money totalIncome({
    required BudgetPeriod period,
    required List<IncomeSource> sources,
    required List<PeriodIncome> periodIncomes,
    required List<Transaction> transactions,
  }) {
    var total = Money.zero;
    for (final source in sources) {
      total += incomeForSource(source, period, periodIncomes);
    }
    for (final t in transactions) {
      if (t.type == TransactionType.income && period.contains(t.occurredOn)) {
        total += t.amount;
      }
    }
    return total;
  }

  static int? _unitsFor(
    String sourceId,
    String periodKey,
    List<PeriodIncome> periodIncomes,
  ) {
    for (final entry in periodIncomes) {
      if (entry.incomeSourceId == sourceId && entry.periodKey == periodKey) {
        return entry.units;
      }
    }
    return null;
  }
}
