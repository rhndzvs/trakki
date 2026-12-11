import '../../../core/formatters/formatters.dart';
import '../../../domain/plan/plan_domain.dart';

/// Spoken summaries of each chart for screen readers, naming each
/// category. Formatting only; the figures come from [PlanSummary].
abstract final class ChartDescriptions {
  static String _month(PlanMonthTotals m) =>
      Formatters.shortMonth(m.month.firstDay);
  static String _peso(int c) => Formatters.currency(c);

  /// Every category but Savings, in the plan's order: what the expenses
  /// chart stacks.
  static List<Category> spendingCategories(PlanSummary s) => [
    for (final c in s.categories)
      if (c.category.kind != CategoryKind.savings) c.category,
  ];

  static String allowance(PlanSummary s) =>
      'Bar chart of monthly allowance. '
      '${s.months.map((m) => '${_month(m)}: ${_peso(m.income)}').join('. ')}.';

  static String expenses(PlanSummary s) {
    final cats = spendingCategories(s);
    return 'Stacked bar chart of monthly expenses by category. '
        '${s.months.map((m) => '${_month(m)}: ${cats.map((c) => '${c.name} ${_peso(m.spentByCategory[c.id] ?? 0)}').join(', ')}').join('. ')}.';
  }

  static String savings(PlanSummary s) {
    final last = s.months.last;
    return 'Line chart of savings over the internship. '
        'By ${_month(last)}: saved ${_peso(last.cumulativeSaved)} of a '
        '${_peso(last.cumulativeSavingsGoal)} goal. '
        '${s.months.map((m) => '${_month(m)}: ${_peso(m.cumulativeSaved)}').join('. ')}.';
  }

  static String split(PlanMonthView month, PlanSplit split) =>
      'Donut chart of the budget split for '
      '${Formatters.monthYear(month.span.start)}. Allowance '
      '${_peso(split.income)}. '
      '${split.slices.map((s) => '${month.result[s.categoryId]!.category.name}: ${_peso(s.amount)}, '
          '${Formatters.percent(s.shareBasisPoints / 100)}').join('. ')}.';

  static String budgetVsActual(PlanSummary s) =>
      'Grouped bar chart of budget versus actual for each category. '
      '${s.categories.map((c) => '${c.category.name}: budget ${_peso(c.budget)}, '
          'actual ${_peso(c.actual)}').join('. ')}.';
}
