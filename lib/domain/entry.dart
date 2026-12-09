import 'calendar.dart';
import 'budget_category.dart';

/// One itemized Savings, Wants or Family Support record.
class Entry {
  Entry({
    this.id,
    required this.category,
    required DateTime date,
    required this.note,
    required this.amount,
  }) : assert(category != BudgetCategory.commute, 'Commute is never itemized'),
       date = dateOnly(date);

  /// Null until stored.
  final int? id;
  final BudgetCategory category;
  final DateTime date;
  final String note;

  /// Centavos.
  final int amount;
}

/// Sum of entry amounts for [category].
int sumEntries(Iterable<Entry> entries, BudgetCategory category) => entries
    .where((e) => e.category == category)
    .fold(0, (sum, e) => sum + e.amount);
