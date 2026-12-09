import 'budget_calculator.dart';
import 'budget_settings.dart';
import 'entry.dart';
import 'month_budget.dart';
import 'month_health.dart';
import 'month_record.dart';
import 'month_span.dart';

/// Everything a screen needs about one month: the record, its date span,
/// its entries and the calculated budget.
class MonthView {
  const MonthView({
    required this.record,
    required this.span,
    required this.entries,
    required this.budget,
    required this.insideInternship,
  });

  final MonthRecord record;
  final MonthSpan span;
  final List<Entry> entries;
  final MonthBudget budget;

  /// False for a month kept after the internship dates moved away from it.
  final bool insideInternship;

  MonthHealth get health => monthHealthOf(record.inputs, budget);
}

/// Combines a stored month with the settings and its entries.
MonthView buildMonthView(
  MonthRecord record,
  BudgetSettings settings,
  List<Entry> entries,
) {
  return MonthView(
    record: record,
    span: monthSpanFor(
      year: record.year,
      month: record.month,
      internshipStart: settings.internshipStart,
      internshipEnd: settings.internshipEnd,
    ),
    insideInternship: isMonthInPeriod(
      year: record.year,
      month: record.month,
      internshipStart: settings.internshipStart,
      internshipEnd: settings.internshipEnd,
    ),
    entries: entries,
    budget: calculateMonth(
      inputs: record.inputs,
      commuteRatePerDay: settings.commuteRatePerDay,
      maxMonthlyCommuteBudget: settings.maxMonthlyCommuteBudget,
      entries: entries,
    ),
  );
}
