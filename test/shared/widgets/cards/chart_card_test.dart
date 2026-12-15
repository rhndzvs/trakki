import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/cards/chart_card.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the title, subtitle, chart, and legend', (tester) async {
    await pumpInApp(
      tester,
      const ChartCard(
        title: 'Income per period',
        subtitle: 'Every source',
        chart: Text('chart'),
        legend: Text('legend'),
      ),
    );
    expect(find.text('Income per period'), findsOneWidget);
    expect(find.text('Every source'), findsOneWidget);
    expect(find.text('chart'), findsOneWidget);
    expect(find.text('legend'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Income per period')),
      matchesSemantics(label: 'Income per period', isHeader: true),
    );
  });

  testWidgets('the empty state replaces the chart and the legend', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ChartCard(
        title: 'Spending',
        chart: Text('chart'),
        legend: Text('legend'),
        empty: Text('Nothing yet'),
      ),
    );
    expect(find.text('Nothing yet'), findsOneWidget);
    expect(find.text('chart'), findsNothing);
    expect(find.text('legend'), findsNothing);
  });
}
