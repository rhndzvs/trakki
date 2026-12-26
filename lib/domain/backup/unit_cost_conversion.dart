import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/utils/date_only.dart';
import '../models/budget_period.dart';

/// The expense that replaces one month's rate × quantity cost.
typedef UnitCostExpense = ({int amountMinor, String occurredOn, String note});

/// Turns the costs of the old rate × quantity categories (before schema 6)
/// into normal expenses.
///
/// The database migration and the backup upgrade step both use this, so an
/// updated phone and a restored backup hold the same expenses. Each one keeps
/// the id and last-changed time of the allocation it came from.
abstract final class UnitCostConversion {
  /// The database text of the old category kind.
  static const String oldKind = 'rate_quantity';

  /// The longest unit name the old app could save.
  static const int maxUnitLabelLength = 20;

  /// Inside the period that starts in the same month for every start day the
  /// app allows (1 to 28), so a later start day change never moves the cost
  /// to another period.
  static const int _pastDay = 28;

  /// The expense for one allocation, or null when there is nothing to log: no
  /// rate, no quantity, a cost of zero, or a period that starts after
  /// [today], because no expense may have a future date.
  static UnitCostExpense? expenseFor({
    required String periodKey,
    required int? units,
    required int? rateMinor,
    required String? unitLabel,
    required int startDay,
    required DateTime today,
  }) {
    if (units == null || rateMinor == null) {
      return null;
    }
    final rate = Money(rateMinor);
    final cost = rate.times(units);
    final period = BudgetPeriod.fromKey(periodKey, startDay);
    if (!cost.isPositive || period.start.isAfter(today)) {
      return null;
    }
    // Today's period uses its first day, not today: a whole month's cost is
    // not what was spent today, and "This week" would say it was.
    final date = period.contains(today)
        ? period.start
        : DateTime.utc(period.start.year, period.start.month, _pastDay);
    return (
      amountMinor: cost.minor,
      occurredOn: DateOnly.toIso(date),
      note: _note(units, rate, unitLabel?.trim() ?? ''),
    );
  }

  /// "8 onsite days × 220.00", or "8 × 220.00" without a unit name. No
  /// currency symbol: a note does not change when the currency does.
  static String _note(int units, Money rate, String label) {
    final unit = label.isEmpty ? '' : ' $label${units == 1 ? '' : 's'}';
    return '$units$unit × ${MoneyFormatter.grouped(rate)}';
  }
}
