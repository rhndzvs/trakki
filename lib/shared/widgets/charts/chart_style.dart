import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';

/// The value axis of a chart, chosen from Money with integer math.
///
/// THE ONE PLACE MONEY BECOMES A DOUBLE (AGENTS.md, Hard rules): fl_chart
/// positions bars and points with doubles, so [plotY], [maxY] and
/// [interval] turn centavos into doubles for plotting only. No displayed
/// amount ever comes from these doubles: axis labels come from [tickAt]
/// (a Money) and tooltips from the original Money values.
class ChartScale {
  const ChartScale._(this.stepMinor);

  /// A scale whose top line is at or above every value in [values], with
  /// [AppChartSize.guideLines] evenly spaced lines at round amounts. All
  /// zero (or empty) data gets a small scale, so nothing divides by zero.
  factory ChartScale.forValues(Iterable<Money> values) {
    var max = 0;
    for (final v in values) {
      if (v.minor > max) {
        max = v.minor;
      }
    }
    const lines = AppChartSize.guideLines;
    final rawStep = (max + lines - 1) ~/ lines;
    return ChartScale._(_niceStep(rawStep));
  }

  /// One guide line's worth of centavos. Always at least ₱1.
  final int stepMinor;

  /// The smallest 1, 2, 2.5 or 5 times a power of ten that is at least
  /// [raw], and never below 100 centavos.
  static int _niceStep(int raw) {
    const minimum = 100;
    if (raw <= minimum) {
      return minimum;
    }
    var power = 1;
    while (power * 10 <= raw) {
      power *= 10;
    }
    for (final (num, den) in const [(1, 1), (2, 1), (5, 2), (5, 1), (10, 1)]) {
      final candidate = power * num ~/ den;
      if (candidate >= raw) {
        return candidate;
      }
    }
    return power * 10;
  }

  /// The plot position of [money]. For plotting only.
  static double plotY(Money money) => money.minor.toDouble();

  double get maxY => (stepMinor * AppChartSize.guideLines).toDouble();

  double get interval => stepMinor.toDouble();

  /// The amount of the guide line nearest to [plotValue], for its label.
  Money tickAt(double plotValue) =>
      Money(stepMinor * (plotValue / stepMinor).round());
}

/// Shared look for every chart (DESIGN.md section 12): no border, light
/// horizontal guides in `surface2`, `label` text on the axes, tooltips on
/// `surface2` with `textPrimary`.
abstract final class ChartStyle {
  static final FlBorderData border = FlBorderData(show: false);

  static FlGridData grid(AppPalette colors, ChartScale scale) => FlGridData(
    drawVerticalLine: false,
    horizontalInterval: scale.interval,
    getDrawingHorizontalLine: (_) =>
        FlLine(color: colors.surface2, strokeWidth: AppStroke.chartGuide),
  );

  static TextStyle axisText(AppPalette colors) => colors.textStyles.label;

  static TextStyle tooltipText(AppPalette colors) =>
      colors.textStyles.label.copyWith(color: colors.textPrimary);

  static Color tooltipColor(AppPalette colors) => colors.surface2;

  /// Room for the widest left axis label at the user's text size, so
  /// `AED 2.5k` is never cut off.
  static double axisWidth(
    BuildContext context, {
    required ChartScale scale,
    required MoneyFormatter formatter,
  }) {
    final style = DefaultTextStyle.of(context).style
        .merge(axisText(context.colors));
    var widest = 0.0;
    for (var line = 0; line <= AppChartSize.guideLines; line++) {
      final painter = TextPainter(
        text: TextSpan(
          text: formatter.compact(Money(scale.stepMinor * line)),
          style: style,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return math.max(
      AppChartSize.axisReserved,
      widest.ceilToDouble() + AppChartSize.axisGap,
    );
  }

  /// Left axis with short amounts (`₱15k`) and bottom axis with [xLabels].
  /// [axisWidth] is the room for the left labels.
  static FlTitlesData titles(
    AppPalette colors, {
    required double axisWidth,
    required ChartScale scale,
    required MoneyFormatter formatter,
    required List<String> xLabels,
  }) => FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: scale.interval,
        reservedSize: axisWidth,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          space: AppChartSize.axisGap,
          child: Text(
            formatter.compact(scale.tickAt(value)),
            style: axisText(colors),
            maxLines: 1,
          ),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: 1,
        reservedSize: AppChartSize.bottomReserved,
        getTitlesWidget: (value, meta) {
          final index = value.round();
          if (value != index || index < 0 || index >= xLabels.length) {
            return const SizedBox.shrink();
          }
          return SideTitleWidget(
            meta: meta,
            child: SizedBox(
              width: AppChartSize.minGroupWidth,
              child: Text(
                xLabels[index],
                style: axisText(colors),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
    ),
  );

  /// Lays a chart out at [AppChartSize.height]. With more than
  /// [AppChartSize.maxGroupsWithoutScroll] groups it gets a minimum width
  /// per group and scrolls sideways inside its own box, so the page never
  /// scrolls sideways.
  static Widget frame({
    required int groups,
    required double axisWidth,
    required Widget chart,
  }) {
    if (groups <= AppChartSize.maxGroupsWithoutScroll) {
      return SizedBox(height: AppChartSize.height, child: chart);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wanted = axisWidth + groups * AppChartSize.minGroupWidth;
        final width = wanted > constraints.maxWidth
            ? wanted
            : constraints.maxWidth;
        return SizedBox(
          height: AppChartSize.height,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: width, child: chart),
          ),
        );
      },
    );
  }

  /// Wraps [chart] so screen readers hear [summary] instead of the
  /// drawing, which they cannot read.
  static Widget describe({required String summary, required Widget chart}) =>
      Semantics(
        container: true,
        label: summary,
        child: ExcludeSemantics(child: chart),
      );
}
