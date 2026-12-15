import '../../core/money/money.dart';
import '../../core/utils/date_only.dart';
import '../models/allocation.dart';
import '../models/budget_period.dart';
import '../models/category.dart';
import '../models/transaction.dart';

enum CategoryStatus {
  /// Spending: under 90% of the allocation.
  ok,

  /// Spending: 90% up to, but not including, 100%.
  nearLimit,

  /// Spending: exactly 100%. Neutral, not a warning.
  atLimit,

  /// Spending: more than the allocation.
  over,

  /// Savings: the period has not ended yet.
  inProgress,

  /// Savings: the period ended below the target.
  behindTarget,

  /// Savings: the period ended at or above the target.
  onTarget,
}

/// Actual, remaining, progress, and status for one category (PRD.md 6.7).
abstract final class CategoryStatusCalculator {
  /// Spending and savings: expense transactions in the category and period.
  /// Rate × quantity: the allocation's own rate × its units; transactions
  /// are ignored. The category's rate is never read: it is only the default
  /// for new allocations, so changing it cannot rewrite past periods.
  /// No allocation, rate, or units means zero.
  static Money actual({
    required Category category,
    required BudgetPeriod period,
    required Allocation? allocation,
    required List<Transaction> transactions,
  }) {
    if (category.kind == CategoryKind.rateQuantity) {
      final rate = allocation?.unitRate;
      final units = allocation?.units;
      return rate == null || units == null ? Money.zero : rate.times(units);
    }
    var total = Money.zero;
    for (final t in transactions) {
      if (t.type == TransactionType.expense &&
          t.categoryId == category.id &&
          period.contains(t.occurredOn)) {
        total += t.amount;
      }
    }
    return total;
  }

  /// [base] is the allocation, or the target for savings. Can be negative.
  static Money remaining(Money base, Money actual) => base - actual;

  /// Whole basis points of [actual] against [base]. Not clamped. Null when
  /// [base] is zero, because there is nothing to measure against.
  static int? progressBasisPoints(Money actual, Money base) =>
      base.isZero ? null : actual.basisPointsOf(base);

  /// For spending and rate × quantity categories. Integer math only.
  static CategoryStatus spendingStatus(Money actual, Money allocated) {
    if (allocated.isZero) {
      return actual.isPositive ? CategoryStatus.over : CategoryStatus.ok;
    }
    if (actual > allocated) {
      return CategoryStatus.over;
    }
    if (actual == allocated) {
      return CategoryStatus.atLimit;
    }
    // actual / allocated >= 90%, without division.
    if (actual.minor * 10 >= allocated.minor * 9) {
      return CategoryStatus.nearLimit;
    }
    return CategoryStatus.ok;
  }

  /// For savings categories. Never over or at limit: saving more is fine.
  /// [today] is passed in so this stays pure; only its calendar day counts.
  static CategoryStatus savingsStatus({
    required Money actual,
    required Money target,
    required BudgetPeriod period,
    required DateTime today,
  }) {
    if (!DateOnly.of(today).isAfter(period.end)) {
      return CategoryStatus.inProgress;
    }
    return actual < target
        ? CategoryStatus.behindTarget
        : CategoryStatus.onTarget;
  }
}
