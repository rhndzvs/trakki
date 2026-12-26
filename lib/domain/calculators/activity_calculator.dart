import '../../core/money/money.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transfer.dart';

/// Which entries the Activity list shows.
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

class TransfersActivity extends ActivityFilter {
  const TransfersActivity();

  @override
  bool operator ==(Object other) => other is TransfersActivity;

  @override
  int get hashCode => (TransfersActivity).hashCode;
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

/// One row of the Activity list.
sealed class ActivityEntry {
  const ActivityEntry();

  String get id;
  DateTime get occurredOn;
  DateTime? get loggedAt;
}

class TransactionEntry extends ActivityEntry {
  const TransactionEntry(this.transaction);

  final Transaction transaction;

  @override
  String get id => transaction.id;

  @override
  DateTime get occurredOn => transaction.occurredOn;

  @override
  DateTime? get loggedAt => transaction.loggedAt;
}

class TransferEntry extends ActivityEntry {
  const TransferEntry(this.transfer);

  final Transfer transfer;

  @override
  String get id => transfer.id;

  @override
  DateTime get occurredOn => transfer.occurredOn;

  @override
  DateTime? get loggedAt => transfer.loggedAt;
}

/// The entries of one day, newest first.
class ActivityDay {
  const ActivityDay({required this.date, required this.entries});

  final DateTime date;
  final List<ActivityEntry> entries;
}

/// Everything the Activity list shows for one period and filter.
class ActivitySummary {
  const ActivitySummary({
    required this.days,
    required this.spent,
    required this.saved,
    required this.income,
    required this.hasAnyInPeriod,
    required this.hasTransfers,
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

  /// Whether the period has anything at all, before filtering, so "nothing
  /// yet" and "nothing for this filter" can be told apart.
  final bool hasAnyInPeriod;

  /// Whether the period has a transfer, before filtering.
  final bool hasTransfers;

  bool get isEmpty => days.isEmpty;
}

abstract final class ActivityCalculator {
  /// Filters the period's live [transactions] and [transfers] and groups
  /// them by day, newest day first. Within a day, the last one logged comes
  /// first, then `id` decides. The order they arrive in never matters.
  /// [categories] should include archived ones, so old transactions still
  /// know their kind.
  ///
  /// Transfers are never part of the totals: that money was neither earned,
  /// spent, nor saved.
  static ActivitySummary summarize({
    required List<Transaction> transactions,
    required List<Transfer> transfers,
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

    final entries = <ActivityEntry>[
      for (final t in shown) TransactionEntry(t),
      if (filter is AllActivity || filter is TransfersActivity)
        for (final t in transfers) TransferEntry(t),
    ]..sort(_newestFirst);
    final days = <ActivityDay>[];
    for (final entry in entries) {
      if (days.isEmpty || days.last.date != entry.occurredOn) {
        days.add(ActivityDay(date: entry.occurredOn, entries: [entry]));
      } else {
        days.last.entries.add(entry);
      }
    }

    return ActivitySummary(
      days: days,
      spent: spent,
      saved: saved,
      income: income,
      hasAnyInPeriod: transactions.isNotEmpty || transfers.isNotEmpty,
      hasTransfers: transfers.isNotEmpty,
    );
  }

  static final DateTime _unknown = DateTime.utc(0);

  static int _newestFirst(ActivityEntry a, ActivityEntry b) {
    final byDate = b.occurredOn.compareTo(a.occurredOn);
    if (byDate != 0) {
      return byDate;
    }
    final byLogged = (b.loggedAt ?? _unknown).compareTo(a.loggedAt ?? _unknown);
    return byLogged != 0 ? byLogged : b.id.compareTo(a.id);
  }

  static bool _matches(Transaction t, ActivityFilter filter) =>
      switch (filter) {
        AllActivity() => true,
        IncomeActivity() => t.type == TransactionType.income,
        TransfersActivity() => false,
        CategoryActivity(:final categoryId) =>
          t.type == TransactionType.expense && t.categoryId == categoryId,
      };
}
