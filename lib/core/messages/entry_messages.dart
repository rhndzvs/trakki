import '../../domain/plan/plan_domain.dart';
import '../formatters/formatters.dart';

/// Short confirmations and errors for adding an itemized entry.
abstract final class EntryMessages {
  /// "Added ₱1,800.00 to Wants in December 2026."
  static String added(int amount, Category category, PlanMonthView month) =>
      'Added ${Formatters.currency(amount)} to ${category.name} '
      'in ${Formatters.monthYear(month.span.start)}.';

  static const notAdded = "Couldn't add that entry. Try adding it again.";

  static const noMonths =
      'There are no months to add to yet. Check your internship dates in '
      'Settings.';
}
