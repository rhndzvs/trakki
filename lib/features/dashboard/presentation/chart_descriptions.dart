import '../../../core/formatters/formatters.dart';
import '../../../domain/domain.dart';

/// Spoken summaries of each chart for screen readers. Formatting only; the
/// figures come from [DashboardSummary].
abstract final class ChartDescriptions {
  static String _month(MonthTotals m) => Formatters.shortMonth(m.month);
  static String _peso(int c) => Formatters.currency(c);

  static String allowance(DashboardSummary s) =>
      'Bar chart of monthly allowance. '
      '${s.months.map((m) => '${_month(m)}: ${_peso(m.allowance)}').join('. ')}.';

  static String expenses(DashboardSummary s) =>
      'Stacked bar chart of monthly expenses by category. '
      '${s.months.map((m) => '${_month(m)}: Commute ${_peso(m.commute)}, '
          'Wants ${_peso(m.wants)}, Family Support ${_peso(m.family)}').join('. ')}.';

  static String savings(DashboardSummary s) {
    final last = s.months.last;
    return 'Line chart of savings over the internship. '
        'By ${_month(last)}: saved ${_peso(last.cumulativeSavings)} of a '
        '${_peso(last.cumulativeSavingsGoal)} goal. '
        '${s.months.map((m) => '${_month(m)}: ${_peso(m.cumulativeSavings)}').join('. ')}.';
  }

  static String split(MonthView month, BudgetSplit split) =>
      'Donut chart of the budget split for '
      '${Formatters.monthYear(month.span.start)}. Allowance '
      '${_peso(split.allowance)}. '
      '${split.slices.map((s) => '${s.category.label}: ${_peso(s.amount)}, '
          '${Formatters.percent(s.shareBasisPoints / 100)}').join('. ')}.';

  static String budgetVsActual(DashboardSummary s) =>
      'Grouped bar chart of budget versus actual for each category. '
      '${s.categories.map((c) => '${c.category.label}: budget ${_peso(c.budget)}, '
          'actual ${_peso(c.actual)}').join('. ')}.';
}
