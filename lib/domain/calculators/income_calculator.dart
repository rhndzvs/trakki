import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';

/// Income for a budget period (PRD.md section 6.2).
///
/// A source's income comes only from that period's [PeriodIncome] entry,
/// which holds the amount saved for that period. The source itself is used
/// only for its pay model, never its current amount, so changing a source's
/// default or archiving it does not change past periods. Archived sources
/// are not filtered out: a past period keeps counting them.
abstract final class IncomeCalculator {
  /// Fixed: the entry's amount. Per day: the entry's daily rate × workdays,
  /// zero when workdays are empty. No entry for [period]: zero.
  static Money incomeForSource(
    IncomeSource source,
    BudgetPeriod period,
    List<PeriodIncome> periodIncomes,
  ) {
    final entry = _entryFor(source.id, period.key, periodIncomes);
    if (entry == null) {
      return Money.zero;
    }
    switch (source.payModel) {
      case PayModel.fixed:
        return entry.amount;
      case PayModel.perDay:
        final units = entry.units;
        return units == null ? Money.zero : entry.amount.times(units);
    }
  }

  /// Every given source's income plus one-off income transactions in
  /// [period]. Expense transactions are ignored.
  static Money totalIncome({
    required BudgetPeriod period,
    required List<IncomeSource> sources,
    required List<PeriodIncome> periodIncomes,
    required List<Transaction> transactions,
  }) {
    var total = oneOffIncome(period, transactions);
    for (final source in sources) {
      total += incomeForSource(source, period, periodIncomes);
    }
    return total;
  }

  /// Income transactions in [period], such as a gift or a one-off gig.
  /// Expense transactions are ignored.
  static Money oneOffIncome(
    BudgetPeriod period,
    List<Transaction> transactions,
  ) {
    var total = Money.zero;
    for (final t in transactions) {
      if (t.type == TransactionType.income && period.contains(t.occurredOn)) {
        total += t.amount;
      }
    }
    return total;
  }

  static PeriodIncome? _entryFor(
    String sourceId,
    String periodKey,
    List<PeriodIncome> periodIncomes,
  ) {
    for (final entry in periodIncomes) {
      if (entry.incomeSourceId == sourceId && entry.periodKey == periodKey) {
        return entry;
      }
    }
    return null;
  }
}
