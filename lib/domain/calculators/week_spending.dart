import '../../core/money/money.dart';
import '../models/category.dart';
import '../models/transaction.dart';

/// One day of [WeekSpending].
class WeekDay {
  const WeekDay({
    required this.date,
    required this.spent,
    required this.isToday,
    required this.isFuture,
  });

  final DateTime date;

  /// Always zero for a day still to come.
  final Money spent;
  final bool isToday;
  final bool isFuture;
}

/// What was spent on each day of the calendar week that contains today,
/// Sunday to Saturday (PRD 6.15).
///
/// Counts dated expenses in Spending categories only, archived ones
/// included. Savings and income are not spending, and rate × quantity costs
/// have no dates, so the total can be lower than "Spent" for the same days.
class WeekSpending {
  const WeekSpending._({required this.days, required this.total});

  /// [transactions] may hold any dates. [categories] should include archived
  /// ones. [today] is a date with no time (`DateOnly`).
  factory WeekSpending.from({
    required List<Transaction> transactions,
    required List<Category> categories,
    required DateTime today,
  }) {
    final spendingIds = {
      for (final c in categories)
        if (c.kind == CategoryKind.spending) c.id,
    };
    // `weekday` is 1 (Monday) to 7 (Sunday), so Sunday is 0 days back.
    final sunday = today.day - today.weekday % DateTime.daysPerWeek;
    final byDate = <DateTime, Money>{};
    for (final t in transactions) {
      if (t.type == TransactionType.expense &&
          spendingIds.contains(t.categoryId) &&
          !t.occurredOn.isAfter(today)) {
        byDate[t.occurredOn] =
            (byDate[t.occurredOn] ?? Money.zero) + t.amount;
      }
    }

    final days = [
      for (var i = 0; i < DateTime.daysPerWeek; i++)
        _day(DateTime.utc(today.year, today.month, sunday + i), today, byDate),
    ];
    return WeekSpending._(
      days: days,
      total: days.fold(Money.zero, (sum, d) => sum + d.spent),
    );
  }

  static WeekDay _day(
    DateTime date,
    DateTime today,
    Map<DateTime, Money> byDate,
  ) => WeekDay(
    date: date,
    spent: byDate[date] ?? Money.zero,
    isToday: date == today,
    isFuture: date.isAfter(today),
  );

  /// Seven days, Sunday first.
  final List<WeekDay> days;
  final Money total;

  DateTime get start => days.first.date;
  DateTime get end => days.last.date;
}
