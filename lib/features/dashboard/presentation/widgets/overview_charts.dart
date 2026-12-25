import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/dashboard_aggregator.dart';
import '../../../../shared/widgets/cards/chart_card.dart';
import '../../../../shared/widgets/charts/app_bar_chart.dart';
import '../../../../shared/widgets/charts/app_line_chart.dart';
import '../../../../shared/widgets/charts/chart_legend.dart';
import '../../../../shared/widgets/charts/chart_series.dart';

/// The Overview charts, stacked: four, or three for a single period. Every
/// value comes from [DashboardSummary]; nothing is added up here. No danger
/// color anywhere, and savings never looks like a warning.
class OverviewCharts extends StatelessWidget {
  const OverviewCharts({
    required this.summary,
    required this.formatter,
    super.key,
  });

  final DashboardSummary summary;
  final MoneyFormatter formatter;

  static const String noIncome = 'No income in this range.';
  static const String noSpending = 'No spending logged in this range.';
  static const String noSavings =
      'No savings category yet. Add one in Settings.';
  static const String noCategories = 'No categories yet. Add some in Settings.';

  /// "Nov", or "Nov 26" when the range crosses a year.
  List<String> get _periodLabels {
    final periods = summary.periods;
    final crossesYear =
        periods.isNotEmpty &&
        periods.first.start.year != periods.last.start.year;
    return [
      for (final p in periods)
        DateFormatter.shortMonth(p.start, withYear: crossesYear),
    ];
  }

  String _pairs(List<String> labels, List<Money> values) => [
    for (var i = 0; i < labels.length; i++)
      '${labels[i]} ${formatter.format(values[i])}',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labels = _periodLabels;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _income(colors, labels),
        const SizedBox(height: AppSpacing.cardGap),
        // For one period, "Where it went" above shows the same amounts.
        if (summary.periods.length > 1) ...[
          _spending(colors, labels),
          const SizedBox(height: AppSpacing.cardGap),
        ],
        _savings(colors, labels),
        const SizedBox(height: AppSpacing.cardGap),
        _budgetVersusActual(colors),
      ],
    );
  }

  Widget _income(AppPalette colors, List<String> labels) {
    const title = 'Income per period';
    final values = summary.incomeSeries;
    return ChartCard(
      title: title,
      empty: values.every((v) => v.isZero) ? const _ChartEmpty(noIncome) : null,
      chart: AppBarChart(
        xLabels: labels,
        formatter: formatter,
        semanticLabel: '$title: ${_pairs(labels, values)}',
        series: [
          ChartSeries(name: 'Income', color: colors.accent, values: values),
        ],
      ),
    );
  }

  Widget _spending(AppPalette colors, List<String> labels) {
    const title = 'Spending by category';
    final series = [
      for (final s in summary.spendingSeries)
        if (s.values.any((v) => !v.isZero))
          ChartSeries(
            name: s.category.name,
            color: colors.category(s.category.colorKey),
            values: s.values,
          ),
    ];
    final perPeriod = [
      for (var i = 0; i < labels.length; i++)
        '${labels[i]}: ${[for (final s in series)
          if (!s.values[i].isZero) '${s.name} ${formatter.format(s.values[i])}'].join(', ')}',
    ];
    return ChartCard(
      title: title,
      empty: series.isEmpty ? const _ChartEmpty(noSpending) : null,
      chart: AppBarChart(
        mode: AppBarChartMode.stacked,
        xLabels: labels,
        formatter: formatter,
        semanticLabel: '$title: ${perPeriod.join('; ')}',
        series: series,
      ),
      legend: ChartLegend(series: series),
    );
  }

  Widget _savings(AppPalette colors, List<String> labels) {
    const title = 'Savings progress';
    final saved = summary.savedCumulative;
    final target = summary.targetCumulative;
    final series = [
      ChartSeries(name: 'Saved', color: colors.accent, values: saved),
      ChartSeries(
        name: 'Target',
        color: colors.primarySoft,
        values: target,
        dashed: true,
      ),
    ];
    final perPeriod = [
      for (var i = 0; i < labels.length; i++)
        '${labels[i]} saved ${formatter.format(saved[i])} '
            'of ${formatter.format(target[i])} target',
    ];
    return ChartCard(
      title: title,
      subtitle: 'Running total since the start of the range.',
      empty: summary.hasSavingsCategory ? null : const _ChartEmpty(noSavings),
      chart: AppLineChart(
        xLabels: labels,
        formatter: formatter,
        semanticLabel: '$title: ${perPeriod.join(', ')}',
        series: series,
      ),
      legend: ChartLegend(series: series),
    );
  }

  Widget _budgetVersusActual(AppPalette colors) {
    const title = 'Budget versus actual';
    final totals = summary.categoryTotals;
    final series = [
      ChartSeries(
        name: 'Budget',
        color: colors.primarySoft,
        values: [for (final t in totals) t.budget],
      ),
      ChartSeries(
        name: 'Actual',
        color: colors.accent,
        values: [for (final t in totals) t.actual],
      ),
    ];
    final perCategory = [
      for (final t in totals)
        '${t.category.name} budget ${formatter.format(t.budget)}, '
            'actual ${formatter.format(t.actual)}',
    ];
    return ChartCard(
      title: title,
      empty: totals.isEmpty ? const _ChartEmpty(noCategories) : null,
      chart: AppBarChart(
        xLabels: [for (final t in totals) t.category.name],
        formatter: formatter,
        semanticLabel: '$title: ${perCategory.join('; ')}',
        series: series,
      ),
      legend: ChartLegend(series: series),
    );
  }
}

class _ChartEmpty extends StatelessWidget {
  const _ChartEmpty(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.textStyles.bodySmall,
      ),
    );
  }
}
