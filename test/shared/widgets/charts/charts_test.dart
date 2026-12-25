import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/core/money/currencies.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/shared/widgets/charts/app_bar_chart.dart';
import 'package:trakki/shared/widgets/charts/app_line_chart.dart';
import 'package:trakki/shared/widgets/charts/chart_legend.dart';
import 'package:trakki/shared/widgets/charts/chart_series.dart';
import 'package:trakki/shared/widgets/charts/chart_style.dart';

import '../../../support/app_fonts.dart';
import '../widget_harness.dart';

/// Charts are checked for building and for their screen-reader summary,
/// never for pixels.
void main() {
  const formatter = MoneyFormatter();

  List<String> labels(int n) => [for (var i = 0; i < n; i++) 'P$i'];

  ChartSeries series(String name, List<int> minor, {bool dashed = false}) =>
      ChartSeries(
        name: name,
        color: AppColors.primary,
        values: [for (final m in minor) Money(m)],
        dashed: dashed,
      );

  Future<void> pumpChart(WidgetTester tester, Widget chart) =>
      pumpInApp(tester, SizedBox(width: 360, child: chart));

  group('ChartScale', () {
    test('all zero data still has a positive scale', () {
      final scale = ChartScale.forValues([Money.zero, Money.zero]);
      expect(scale.stepMinor, 100);
      expect(scale.maxY, greaterThan(0));
    });

    test('round steps from integer math, top line above every value', () {
      final scale = ChartScale.forValues([const Money(1400000)]);
      expect(scale.stepMinor, 500000); // ₱5k a line, ₱20k on top
      expect(scale.maxY, greaterThanOrEqualTo(1400000));
      expect(scale.tickAt(1000000), const Money(1000000));
      expect(ChartScale.forValues([const Money(1000000)]).stepMinor, 250000);
    });
  });

  for (final mode in AppBarChartMode.values) {
    group('AppBarChart ${mode.name}', () {
      testWidgets('all zero data builds', (tester) async {
        await pumpChart(
          tester,
          AppBarChart(
            mode: mode,
            xLabels: labels(3),
            series: [
              series('A', [0, 0, 0]),
              series('B', [0, 0, 0]),
            ],
            formatter: formatter,
            semanticLabel: 'Zeros',
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Zeros'), findsOneWidget);
      });

      testWidgets('one period builds', (tester) async {
        await pumpChart(
          tester,
          AppBarChart(
            mode: mode,
            xLabels: labels(1),
            series: [
              series('A', [1400000]),
            ],
            formatter: formatter,
            semanticLabel: 'One',
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(SingleChildScrollView), findsNothing);
      });

      testWidgets('more than 8 periods scroll inside the chart', (
        tester,
      ) async {
        await pumpChart(
          tester,
          AppBarChart(
            mode: mode,
            xLabels: labels(12),
            series: [series('A', List.filled(12, 50000))],
            formatter: formatter,
            semanticLabel: 'Twelve',
          ),
        );
        expect(tester.takeException(), isNull);
        final scroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(scroll.scrollDirection, Axis.horizontal);
      });
    });
  }

  group('AppLineChart', () {
    testWidgets('all zero, one point, and 12 points build', (tester) async {
      for (final n in [1, 3, 12]) {
        await pumpChart(
          tester,
          AppLineChart(
            xLabels: labels(n),
            series: [
              series('Saved', List.filled(n, 0)),
              series('Target', List.filled(n, n * 1000), dashed: true),
            ],
            formatter: formatter,
            semanticLabel: 'Line $n',
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Line $n'), findsOneWidget);
      }
    });
  });

  group('axis labels', () {
    setUpAll(loadAppFonts);

    for (final scale in [1.0, 2.0]) {
      testWidgets('are whole for every currency at ${scale}x text', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        for (final currency in Currencies.all) {
          final money = MoneyFormatter(symbol: currency.symbol);
          for (final chart in <Widget>[
            AppBarChart(
              xLabels: labels(2),
              series: [
                series('A', [1000000, 500000]),
              ],
              formatter: money,
              semanticLabel: 'Bars',
            ),
            AppLineChart(
              xLabels: labels(2),
              series: [
                series('A', [1000000, 500000]),
              ],
              formatter: money,
              semanticLabel: 'Line',
            ),
          ]) {
            await pumpChart(tester, chart);
            // Lines at 2.5k, 5k, 7.5k, and 10k.
            final label = find.text(money.compact(const Money(250000)));
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(of: label, matching: find.byType(RichText)),
            );
            expect(
              paragraph.size.width,
              greaterThanOrEqualTo(
                paragraph.getMaxIntrinsicWidth(double.infinity) - 0.01,
              ),
              reason: currency.code,
            );
            expect(
              tester.getRect(label).left,
              greaterThanOrEqualTo(tester.getRect(find.byWidget(chart)).left),
              reason: currency.code,
            );
          }
        }
      });
    }

    testWidgets('peso charts keep their width at normal text', (tester) async {
      late double width;
      await pumpInApp(
        tester,
        Builder(
          builder: (context) {
            width = ChartStyle.axisWidth(
              context,
              scale: ChartScale.forValues([const Money(1000000)]),
              formatter: formatter,
            );
            return const SizedBox();
          },
        ),
      );
      expect(width, AppChartSize.axisReserved);
    });
  });

  testWidgets('ChartLegend shows every series name', (tester) async {
    await pumpInApp(
      tester,
      ChartLegend(
        series: [
          series('Saved', [1]),
          series('Target', [1], dashed: true),
        ],
      ),
    );
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Target'), findsOneWidget);
  });
}
