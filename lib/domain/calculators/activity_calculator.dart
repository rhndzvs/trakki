import '../../core/money/money.dart';
import '../models/category.dart';
import '../models/transaction.dart';

/// Which transactions the Activity list shows.
sealed class ActivityFilter {
  const ActivityFilter();
}

class AllActivity extends ActivityFilter {
  const AllActivity();

  @override
  bool operator ==(Object other) => other is AllActivity;

  @override
  int get hashCode => (AllActivity).hashCode;
}

class IncomeActivity extends ActivityFilter {
  const IncomeActivity();

  @override
  bool operator ==(Object other) => other is IncomeActivity;

  @override
  int get hashCode => (IncomeActivity).hashCode;
}

class CategoryActivity extends ActivityFilter {
  const CategoryActivity(this.categoryId);

  final String categoryId;

  @override
  bool operator ==(Object other) =>
      other is CategoryActivity && other.categoryId == categoryId;

  @override
  int get hashCode => categoryId.hashCode;
}

/// The transactions of one day, newest first.
class ActivityDay {
  const ActivityDay({required this.date, required this.transactions});

  final DateTime date;
  final List<Transaction> transactions;
}

/// Everything the Activity list shows for one period and filter.
class ActivitySummary {
  const ActivitySummary({
    required this.days,
    required this.spent,
    required this.saved,
    required this.income,
    required this.hasAnyInPeriod,
  });

  /// Newest day first.
  final List<ActivityDay> days;

  /// Expenses in categories that are not savings, among those shown.
  final Money spent;

  /// Deposits into savings categories, among those shown. Kept apart from
  /// [spent]: saving is not spending.
  final Money saved;

  /// Income among those shown.
  final Money income;

  /// Whether the period has any transactions at all, before filtering, so
  /// "nothing yet" and "nothing for this filter" can be told apart.
  final bool hasAnyInPeriod;

  bool get isEmpty => days.isEmpty;
}

abstract final class ActivityCalculator {
  /// Filters [transactions] (the period's live ones) and groups them by
  /// day, newest day first. Dates decide the day order, never the order
  /// the list arrives in. Within a day, the given order is kept: the
  /// repository lists newest-entered first, and a date has no time to sort
  /// by. [categories] should include archived ones, so old transactions
  /// still know their kind.
  static ActivitySummary summarize({
    required List<Transaction> transactions,
    required List<Category> categories,
    required ActivityFilter filter,
  }) {
    final kinds = {for (final c in categories) c.id: c.kind};
    final shown = [
      for (final t in transactions)
        if (_matches(t, filter)) t,
    ];

    var spent = Money.zero;
    var saved = Money.zero;
    var income = Money.zero;
    for (final t in shown) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else if (kinds[t.categoryId] == CategoryKind.savings) {
        saved += t.amount;
      } else {
        spent += t.amount;
      }
    }

    // Stable sort by date, newest first; same-day items keep the given
    // (newest-first) order.
    final indexed = shown.indexed.toList()
      ..sort((a, b) {
        final byDate = b.$2.occurredOn.compareTo(a.$2.occurredOn);
        return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
      });
    final days = <ActivityDay>[];
    for (final (_, t) in indexed) {
      if (days.isEmpty || days.last.date != t.occurredOn) {
        days.add(ActivityDay(date: t.occurredOn, transactions: [t]));
      } else {
        days.last.transactions.add(t);
      }
    }

    return ActivitySummary(
      days: days,
      spent: spent,
      saved: saved,
      income: income,
      hasAnyInPeriod: transactions.isNotEmpty,
    );
  }

  static bool _matches(Transaction t, ActivityFilter filter) =>
      switch (filter) {
        AllActivity() => true,
        IncomeActivity() => t.type == TransactionType.income,
        CategoryActivity(:final categoryId) =>
          t.type == TransactionType.expense && t.categoryId == categoryId,
      };
}
