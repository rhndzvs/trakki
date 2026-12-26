import '../../core/money/money.dart';
import '../models/budget_period.dart';
import '../models/income_source.dart';
import '../models/period_income.dart';
import '../models/transaction.dart';

/// Income for a budget period (PRD.md section 6.2).
///
/// **One salary counts once.** There are two totals, and nothing may add
/// them together:
/// - [totalIncome], for Budget and Insights: what the sources are expected
///   to pay, plus one-off income.
/// - [receivedIncome], for Home: what really came in, received pay and
///   one-off income.
///
/// A source's income comes only from that period's [PeriodIncome] entry,
/// which holds the amount saved for that period. The source itself is used
/// only for its pay model, never its current amount, so changing a source's
/// default or archiving it does not change past periods. Archived sources
/// are not filtered out: a past period keeps counting them.
abstract final class IncomeCalculator {
  /// What the source is expected to pay, received or not.
  ///
  /// Fixed: the entry's amount × how many times it is paid. Per day: the
  /// entry's daily rate × workdays, zero when workdays are empty. No entry
  /// for [period]: zero.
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
        return entry.amount.times(entry.timesPaid);
      case PayModel.perDay:
        final units = entry.units;
        return units == null ? Money.zero : entry.amount.times(units);
    }
  }

  /// Every given source's expected income plus one-off income in [period].
  /// Received pay is ignored: the expected income already has it.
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

  /// Income from no source, such as a gift or a one-off gig. Leaving out
  /// received pay here is what keeps a salary from counting twice.
  static Money oneOffIncome(
    BudgetPeriod period,
    List<Transaction> transactions,
  ) => _sum(period, transactions, (t) => !t.isPay);

  /// The money that really came in: every income transaction dated in
  /// [period], received pay included. Never expected income.
  static Money receivedIncome(
    BudgetPeriod period,
    List<Transaction> transactions,
  ) => _sum(period, transactions, (_) => true);

  static Money _sum(
    BudgetPeriod period,
    List<Transaction> transactions,
    bool Function(Transaction income) counts,
  ) {
    var total = Money.zero;
    for (final t in transactions) {
      if (t.type == TransactionType.income &&
          period.contains(t.occurredOn) &&
          counts(t)) {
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
