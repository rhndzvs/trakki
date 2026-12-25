import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/week_spending.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/charts/chart_style.dart';
import '../../../../shared/widgets/display/money_text.dart';

/// What was spent on each day of this week, Sunday to Saturday (PRD 6.15).
/// Tapping a day shows its amount above its bar, and tapping it again hides
/// it.
class WeekCard extends StatefulWidget {
  const WeekCard({required this.week, required this.formatter, super.key});

  final WeekSpending week;
  final MoneyFormatter formatter;

  static const String title = 'This week';

  @override
  State<WeekCard> createState() => _WeekCardState();
}

class _WeekCardState extends State<WeekCard> {
  /// A date, not a position, so it never moves to another day when a new
  /// week begins.
  DateTime? _selected;

  void _tap(WeekDay day) =>
      setState(() => _selected = _selected == day.date ? null : day.date);

  @override
  Widget build(BuildContext context) {
    final week = widget.week;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The dates move under the title when large text needs the room.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Semantics(
                header: true,
                child: Text(WeekCard.title, style: context.textStyles.title),
              ),
              Text(
                DateFormatter.week(week.start, week.end),
                style: context.textStyles.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          MoneyText(
            week.total,
            formatter: widget.formatter,
            style: context.textStyles.headline,
          ),
          const SizedBox(height: AppSpacing.lg),
          ChartStyle.describe(summary: _summary, chart: _chart(context)),
        ],
      ),
    );
  }

  /// "Spending by day: Sun Nov 15, 2026 ₱0.00; Mon Nov 16, 2026 ₱250.00".
  /// Days still to come are left out.
  String get _summary {
    final days = [
      for (final d in widget.week.days)
        if (!d.isFuture)
          '${DateFormatter.weekday(d.date)} ${DateFormatter.day(d.date)} '
              '${widget.formatter.format(d.spent)}',
    ];
    return 'Spending by day: ${days.join('; ')}';
  }

  Widget _chart(BuildContext context) {
    final days = widget.week.days;
    return Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: AppChartSize.weekHeight,
              child: _WeekBars(
                days: days,
                formatter: widget.formatter,
                selected: _selected,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (final day in days) Expanded(child: _DayLabel(day: day)),
              ],
            ),
          ],
        ),
        // The whole column is the target: a short bar is hard to hit.
        Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final day in days)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: day.spent.isZero ? null : () => _tap(day),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seven bars, each in the middle of its seventh of the width, so they line
/// up with the labels below.
class _WeekBars extends StatelessWidget {
  const _WeekBars({
    required this.days,
    required this.formatter,
    required this.selected,
  });

  final List<WeekDay> days;
  final MoneyFormatter formatter;
  final DateTime? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: ChartScale.forValues(days.map((d) => d.spent)).maxY,
        alignment: BarChartAlignment.spaceAround,
        borderData: ChartStyle.border,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        barTouchData: BarTouchData(
          handleBuiltInTouches: false,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => ChartStyle.tooltipColor(colors),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(
                  formatter.format(days[group.x].spent),
                  ChartStyle.tooltipText(colors),
                ),
          ),
        ),
        barGroups: [
          for (final (i, day) in days.indexed)
            BarChartGroupData(
              x: i,
              showingTooltipIndicators: [
                if (day.date == selected && !day.spent.isZero) 0,
              ],
              barRods: [
                BarChartRodData(
                  toY: ChartScale.plotY(day.spent),
                  color: day.isToday ? colors.accent : colors.primarySoft,
                  width: AppChartSize.weekBarWidth,
                  borderRadius: BorderRadius.zero,
                ),
              ],
            ),
        ],
      ),
      duration: Duration.zero,
    );
  }
}

/// "Sun" over "20", bold for today. Shrinks at large text, because a day is
/// only a seventh of the card.
class _DayLabel extends StatelessWidget {
  const _DayLabel({required this.day});

  final WeekDay day;

  @override
  Widget build(BuildContext context) {
    final style = day.isToday
        ? context.textStyles.bodyStrong
        : context.textStyles.body.copyWith(
            color: context.colors.textSecondary,
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final text in [
          DateFormatter.weekday(day.date),
          '${day.date.day}',
        ])
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: style, maxLines: 1),
          ),
      ],
    );
  }
}
